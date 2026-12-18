import BITCore
import BITCrypto
import BITJWT
import BITNetworking
import FactoryKit
import Foundation
import Spyable

// MARK: - AttestationServiceRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AttestationServiceRepositoryProtocol: Sendable {
  func fetchChallenge() async throws -> AttestationChallenge
  func fetchClientAttestation(_ requestBody: ClientAttestationRequestBody) async throws -> ClientAttestation
  func fetchKeyAttestation(body: KeyAttestationRequestBody, clientAttestation: ClientAttestation) async throws -> KeyAttestation
  func fetchBatchKeyAttestation(body: [KeyAttestationRequestBody], clientAttestation: ClientAttestation) async throws -> [KeyAttestation]
}

// MARK: - AttestationServiceRepository

struct AttestationServiceRepository: AttestationServiceRepositoryProtocol {

  // MARK: Internal

  func fetchChallenge() async throws -> AttestationChallenge {
    do {
      return try await attestationChallengeRepository.fetch(from: AttestationServiceEndpoint.challenge)
    } catch {
      throw mapError(error)
    }
  }

  func fetchClientAttestation(_ requestBody: ClientAttestationRequestBody) async throws -> ClientAttestation {
    do {
      let response = try await networkService.request(AttestationServiceEndpoint.clientAttestation(requestBody))
      let clientAttestationResponse = try JSONDecoder().decode(ClientAttestationResponse.self, from: response.data)

      return try await jwsDecoder.decodeVerified(ClientAttestationJWT.self, from: Data(clientAttestationResponse.clientAttestation.utf8))
    } catch let error as NetworkError where error.status == .badRequest {
      throw AttestationServiceRepositoryError.invalidClientAttestation
    } catch {
      throw mapError(error)
    }
  }

  func fetchKeyAttestation(body: KeyAttestationRequestBody, clientAttestation: ClientAttestation) async throws -> KeyAttestation {
    do {
      let audience = try didResolverHelper.getDid(from: clientAttestation.header.keyIdentifier)
      let challenge = try await attestationChallengeRepository.fetch(from: AttestationServiceEndpoint.challenge)
      let proofOfPossession = try proofOfPossessionGenerator(
        for: body,
        audience: audience,
        challenge: challenge,
        clientAttestation: clientAttestation)

      let keyAttestationResponse: KeyAttestationResponse = try await networkService.request(
        AttestationServiceEndpoint.keyAttestation(body),
        plugins: [
          ClientAttestationPlugin(
            clientAttestation: clientAttestation.rawJWS,
            proofOfPossession: proofOfPossession.rawJWS),
        ])

      return try await decodeKeyAttestation(keyAttestationResponse.keyAttestation)
    } catch {
      throw mapError(error)
    }
  }

  func fetchBatchKeyAttestation(body: [KeyAttestationRequestBody], clientAttestation: ClientAttestation) async throws -> [KeyAttestation] {
    if body.isEmpty {
      return []
    }

    do {
      let audience = try didResolverHelper.getDid(from: clientAttestation.header.keyIdentifier)
      let requestBody = BatchKeyAttestationRequestBody(body)
      let challenge = try await attestationChallengeRepository.fetch(from: AttestationServiceEndpoint.challenge)
      let proofOfPossession = try proofOfPossessionGenerator(
        for: requestBody,
        audience: audience,
        challenge: challenge,
        clientAttestation: clientAttestation)

      let response: BatchKeyAttestationResponse = try await networkService.request(
        AttestationServiceEndpoint.batchKeyAttestations(requestBody),
        plugins: [
          ClientAttestationPlugin(
            clientAttestation: clientAttestation.rawJWS,
            proofOfPossession: proofOfPossession.rawJWS),
        ])

      var keyAttestations = [Int: KeyAttestation]()

      for keyAttestation in response.keyAttestations {
        guard keyAttestations[keyAttestation.id] == nil else {
          throw AttestationServiceRepositoryError.invalidKeyAttestation
        }

        keyAttestations[keyAttestation.id] = try await decodeKeyAttestation(keyAttestation.response)
      }

      guard keyAttestations.count == requestBody.keys.count else {
        throw AttestationServiceRepositoryError.invalidKeyAttestation
      }

      return try requestBody.keys.map {
        guard let keyAttestation = keyAttestations[$0.id] else {
          throw AttestationServiceRepositoryError.invalidKeyAttestation
        }

        return keyAttestation
      }
    } catch {
      throw mapError(error)
    }
  }

  // MARK: Private

  private let errorMap: [NetworkErrorStatus: any Error] = [
    .serviceDeactivated: AttestationServiceRepositoryError.serviceDeactivated,
    .serviceUnavailable: AttestationServiceRepositoryError.serviceDeactivated,
    .timeout: AttestationServiceRepositoryError.timeout,
  ]
  @Injected(\.jwsDecoder) private var jwsDecoder: JWSDecoderProtocol
  @Injected(\NetworkContainer.service) private var networkService: NetworkService
  @Injected(\.proofOfPossessionGenerator) private var proofOfPossessionGenerator: ProofOfPossessionGeneratorProtocol
  @Injected(\.attestationChallengeRepository) private var attestationChallengeRepository: AttestationChallengeRepositoryProtocol
  @Injected(\.didResolverHelper) private var didResolverHelper: DidResolverHelperProtocol

  private func decodeKeyAttestation(_ keyAttestation: String) async throws -> KeyAttestation {
    try await jwsDecoder.decodeVerified(KeyAttestationJWT.self, from: Data(keyAttestation.utf8))
  }

  private func mapError(_ error: Error) -> Error {
    guard let networkError = error as? NetworkError else {
      return error
    }

    return errorMap[networkError.status] ?? error
  }
}

// MARK: - AttestationServiceRepositoryError

public enum AttestationServiceRepositoryError: String, AppError {
  case invalidKeyAttestation = "AS400"
  case invalidClientAttestation = "AS401"
  case timeout = "AS200"
  case serviceDeactivated = "AS500"

  public var failureReason: String? {
    switch self {
    case .invalidKeyAttestation: "Key attestation is invalid. Either none is found or key counts are not matching."
    case .invalidClientAttestation: "The client attestation was rejected from the attestation service backend"
    case .timeout: "Request timeout on the attestation service backend"
    case .serviceDeactivated: "Attestation service is unavailable or deactivated"
    }
  }
}
