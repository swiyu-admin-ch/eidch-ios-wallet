import BITAppAttestation
import BITAppAuth
import BITCore
import BITCrypto
import BITEIDRequestShared
import BITLocalAuthentication
import BITNetworking
import FactoryKit
import Foundation
import Moya
import Spyable

// MARK: - SIDRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol SIDRepositoryProtocol: Sendable {
  func apply(with body: EIDRequestPayload) async throws -> EIDRequestResponse
  func fetchRequestStatus(for caseId: String) async throws -> EIDRequestStatus
  func fetchLegalRepresentantVerification(for requestCaseId: String) async throws -> LegalRepresentantVerificationResponse
  func validateAttestations(_ requestBody: ValidateAttestationsRequestBody) async throws
  func startOnlineSession(caseId: String) async throws
  func pairWallet(caseId: String) async throws -> WalletPairingResponse
  func startAutoVerification(caseId: String, autoVerificationType: AutoVerificationType, isNFCAvailable: Bool) async throws -> AutoVerificationResponse
  func getPairingState(caseId: String, pairingId: String) async throws -> WalletPairingState
  func registerPushId(_ body: PushIdRegistrationBody, caseId: String) async throws
  func abortRequestCase(for caseId: String) async throws
}

// MARK: - SIDRepository

struct SIDRepository: SIDRepositoryProtocol {

  // MARK: Internal

  func apply(with body: EIDRequestPayload) async throws -> EIDRequestResponse {
    let clientAttestationPlugin = try await generateClientAttestationPlugin(for: body)

    do {
      return try await networkService.request(SIDRepositoryEndpoint.apply(body), decoder: eIDRequestResponseDecoder, plugins: [clientAttestationPlugin])
    } catch let error as NetworkError where error.status == .unprocessableEntity {
      throw try parseError(error)
    }
  }

  func fetchRequestStatus(for caseId: String) async throws -> EIDRequestStatus {
    let clientAttestation = try await clientAttestationRepository.get(using: userContext())

    return try await networkService.request(SIDRepositoryEndpoint.getStatus(caseId: caseId), plugins: [ClientAttestationPlugin(clientAttestation: clientAttestation.rawJWS)])
  }

  func fetchLegalRepresentantVerification(for requestCaseId: String) async throws -> LegalRepresentantVerificationResponse {
    let clientAttestation = try await clientAttestationRepository.get(using: userContext())

    do {
      return try await networkService.request(
        SIDRepositoryEndpoint.legalRepresentantVerification(caseId: requestCaseId),
        plugins: [ClientAttestationPlugin(
          clientAttestation: clientAttestation.rawJWS)])
    } catch let error as NetworkError where error.status == .badRequest {
      throw try parseError(error)
    } catch {
      throw SIDRepositoryError.unknownError
    }
  }

  /// Business validation made by the mobile backend, without data integrity (nor Proof of possession).
  func validateAttestations(_ requestBody: ValidateAttestationsRequestBody) async throws {
    do {
      try await networkService.request(SIDRepositoryEndpoint.validateAttestations(requestBody))
    } catch let error as NetworkError where error.status == .unprocessableEntity {
      throw try parseError(error)
    } catch {
      throw SIDRepositoryError.unknownError
    }
  }

  func startOnlineSession(caseId: String) async throws {
    let clientAttestationPlugin = try await generateClientAttestationPlugin(for: EIDRequestEmptyBody())

    do {
      try await networkService.request(SIDRepositoryEndpoint.startOnlineSession(caseId: caseId), plugins: [clientAttestationPlugin])
    } catch let error as NetworkError {
      throw try parseError(error)
    }
  }

  func pairWallet(caseId: String) async throws -> WalletPairingResponse {
    let clientAttestationPlugin = try await generateClientAttestationPlugin(for: EIDRequestEmptyBody())
    let response = try await networkService.request(SIDRepositoryEndpoint.pairWallet(caseId: caseId), plugins: [clientAttestationPlugin])

    return try decryptWalletPairing(from: response)
  }

  func startAutoVerification(caseId: String, autoVerificationType: AutoVerificationType, isNFCAvailable: Bool) async throws -> AutoVerificationResponse {
    let clientAttestationPlugin = try await generateClientAttestationPlugin(for: EIDRequestEmptyBody())

    return try await networkService.request(SIDRepositoryEndpoint.startAutoVerification(caseId: caseId, autoVerificationType: autoVerificationType, isNFCAvailable: isNFCAvailable), plugins: [clientAttestationPlugin])
  }

  func getPairingState(caseId: String, pairingId: String) async throws -> WalletPairingState {
    let clientAttestationPlugin = try await generateClientAttestationPlugin(for: EIDRequestEmptyBody())
    let response: WalletPairingStateResponse = try await networkService.request(SIDRepositoryEndpoint.pairingState(caseId: caseId, pairingId: pairingId), plugins: [clientAttestationPlugin])
    return response.state
  }

  func registerPushId(_ body: PushIdRegistrationBody, caseId: String) async throws {
    let clientAttestationPlugin = try await generateClientAttestationPlugin(for: body)

    try await networkService.request(SIDRepositoryEndpoint.registerPushId(caseId: caseId, body: body), plugins: [clientAttestationPlugin])
  }

  func abortRequestCase(for caseId: String) async throws {
    let clientAttestationPlugin = try await generateClientAttestationPlugin(for: EIDRequestEmptyBody())
    try await networkService.request(SIDRepositoryEndpoint.abort(caseId: caseId), plugins: [clientAttestationPlugin])
  }

  // MARK: Private

  private static let maxDecompressedSize = 1024
  private static let maxCompressedCipherTextLength = 8 * 1024

  @Injected(\.sidBaseUrl) private var sidBaseUrl
  @Injected(\NetworkContainer.service) private var networkService
  @Injected(\.eIDRequestResponseDecoder) private var eIDRequestResponseDecoder
  @Injected(\.proofOfPossessionGenerator) private var proofOfPossessionGenerator
  @Injected(\.attestationChallengeRepository) private var attestationChallengeRepository
  @Injected(\.clientAttestationRepository) private var clientAttestationRepository
  @Injected(\.userSession) private var userSession
  @Injected(\.jweDecrypter) private var jweDecrypter: JWEDecrypterProtocol
  @Injected(\.appAttestationKeyRepository) private var appAttestationKeyRepository: AppAttestationKeyRepositoryProtocol

  private func parseError(_ error: NetworkError) throws -> Error {
    let errorResponse = try JSONDecoder().decode(EIDRequestErrorResponse.self, from: error.response?.data ?? Data())

    guard let firstError = errorResponse.errors.first, let code = firstError.code else {
      return error
    }

    return switch code {
    case .invalidClientAttestation: SIDRepositoryError.invalidClientAttestation
    case .invalidKeyAttestation: SIDRepositoryError.invalidKeyAttestation
    case .insufficientKeyStorageResistance: SIDRepositoryError.insufficientKeyStorageResistance
    case .invalidState: SIDRepositoryError.invalidState
    case .notFound: SIDRepositoryError.unknownError
    case .legalRepresentantNotRequired: SIDRepositoryError.legalRepresentantNotRequired
    case .nonMatchingClientAttestation: SIDRepositoryError.nonMatchingClientAttestation
    case .noChipDocument: SIDRepositoryError.noChipDocument
    }
  }

  private func generateClientAttestationPlugin(for body: Encodable) async throws -> ClientAttestationPlugin {
    let clientAttestation = try await clientAttestationRepository.get(using: userContext())
    let challenge = try await attestationChallengeRepository.fetch(from: SIDRepositoryEndpoint.challenge)
    let proofOfPossession = try proofOfPossessionGenerator(
      for: body,
      audience: sidBaseUrl.absoluteString,
      challenge: challenge,
      clientAttestation: clientAttestation)

    return ClientAttestationPlugin(clientAttestation: clientAttestation.rawJWS, proofOfPossession: proofOfPossession.rawJWS)
  }

  private func userContext() throws -> LAContextProtocol {
    guard userSession.isLoggedIn, let context = userSession.context else {
      throw UserSessionError.notLoggedIn
    }

    return context
  }

  private func decryptWalletPairing(from response: Response) throws -> WalletPairingResponse {
    let clientAttestationKeyPair = try appAttestationKeyRepository.get(for: .client)
    let decryptedPayload = try jweDecrypter.decrypt(
      payload: response.data,
      privateKey: clientAttestationKeyPair.privateKey,
      keyType: .hardware,
      limit: JWESizeLimit(maxDecompressedSize: Self.maxDecompressedSize, maxCompressedCipherTextLength: Self.maxCompressedCipherTextLength))

    return try JSONDecoder().decode(WalletPairingResponse.self, from: decryptedPayload)
  }
}

// MARK: - SIDRepositoryError

enum SIDRepositoryError: String, AppError {
  case unknownError = "SI000"
  case invalidState = "SI001"
  case invalidClientAttestation = "SI400"
  case invalidKeyAttestation = "SI401"
  case insufficientKeyStorageResistance = "SI402"
  case legalRepresentantNotRequired = "SI403"
  case nonMatchingClientAttestation = "SI404"
  case noChipDocument = "SI405"

  // MARK: Internal

  var failureReason: String? {
    switch self {
    case .unknownError: "Encountered an unknown error when fetching from SID"
    case .invalidState: "SID returned error 'AntragInWrongStateException'"
    case .invalidClientAttestation: "SID did not accept client attestation"
    case .invalidKeyAttestation: "SID did not accept key attestation"
    case .insufficientKeyStorageResistance: "SID did not accept key storage resistance"
    case .legalRepresentantNotRequired: "SID does not require legal representant"
    case .nonMatchingClientAttestation: "Client attestation does not match the requested caseId"
    case .noChipDocument: "Document has no NFC chip"
    }
  }
}


extension SIDRepository {
  /// Empty codable struct to generate a Proof of Possesion without body
  fileprivate struct EIDRequestEmptyBody: Codable { }
}
