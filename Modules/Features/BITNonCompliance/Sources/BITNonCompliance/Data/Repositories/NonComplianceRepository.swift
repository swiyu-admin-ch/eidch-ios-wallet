import BITActivity
import BITAppAttestation
import BITAppAuth
import BITCore
import BITJWT
import BITLocalAuthentication
import BITNetworking
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - NonComplianceRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol NonComplianceRepositoryProtocol: Sendable {
  func create(_ report: NonComplianceReport) async throws
  func fetchActorCompliance(for subjectDid: String) async throws -> ActorComplianceResult
}

// MARK: - NonComplianceRepository

struct NonComplianceRepository: NonComplianceRepositoryProtocol {

  // MARK: Internal

  func create(_ report: NonComplianceReport) async throws {
    let body = generateBody(from: report)
    let clientAttestationPlugin = try await generateClientAttestationPlugin(for: body)

    try await networkService.request(NonComplianceEndpoint.report(body), plugins: [clientAttestationPlugin])
  }

  func fetchActorCompliance(for subjectDid: String) async throws -> ActorComplianceResult {
    let trustRegistryURL = try trustRegistryUrlMapper.map(did: subjectDid)
    let response = try await networkService.request(NonComplianceEndpoint.nonComplianceTrustList(url: trustRegistryURL))
    let statement = try await jwsDecoder.decodeVerified(NonComplianceTrustListStatementJWT.self, from: response.data)
    try await trustStatementValidator.validate(statement)

    guard let actor = statement.payload.nonCompliantActors.first(where: { $0.actor == subjectDid }) else {
      return ActorComplianceResult(compliance: .compliant, statement: response.data)
    }
    return ActorComplianceResult(compliance: .notCompliant(actor.reason), statement: response.data)
  }

  // MARK: Private

  @Injected(\.attestationChallengeRepository) private var attestationChallengeRepository
  @Injected(\.clientAttestationRepository) private var clientAttestationRepository
  @Injected(\.jwsDecoder) private var jwsDecoder
  @Injected(\NetworkContainer.service) private var networkService
  @Injected(\.nonComplianceBaseURL) private var baseURL
  @Injected(\.nonComplianceJsonEncoder) private var nonComplianceJsonEncoder
  @Injected(\.proofOfPossessionGenerator) private var proofOfPossessionGenerator
  @Injected(\.trustRegistryUrlMapper) private var trustRegistryUrlMapper
  @Injected(\.trustStatementValidator) private var trustStatementValidator
  @Injected(\.userSession) private var userSession
  @Injected(\.preferredUserLanguageCodes) private var preferredUserLanguageCodes

  private func generateClientAttestationPlugin(for body: Encodable) async throws -> ClientAttestationPlugin {
    let clientAttestation = try await clientAttestationRepository.get(using: userContext())
    let challenge = try await attestationChallengeRepository.fetch(from: NonComplianceEndpoint.challenge)
    let proofOfPossession = try proofOfPossessionGenerator(
      for: body,
      audience: baseURL.absoluteString,
      challenge: challenge,
      clientAttestation: clientAttestation,
      encoder: nonComplianceJsonEncoder)

    return ClientAttestationPlugin(clientAttestation: clientAttestation.rawJWS, proofOfPossession: proofOfPossession.rawJWS)
  }

  private func userContext() throws -> LAContextProtocol {
    guard userSession.isLoggedIn, let context = userSession.context else {
      throw UserSessionError.notLoggedIn
    }

    return context
  }
}

// MARK: Report Body Generation

extension NonComplianceRepository {

  private func generateBody(from report: NonComplianceReport) -> NonComplianceReportBody {
    NonComplianceReportBody(report, language: preferredUserLanguageCodes.first, metadata: metadata(for: report))
  }

  private func metadata(for report: NonComplianceReport) -> NonComplianceReportBody.Metadata {
    switch report.evidence {
    case .verifier(let evidence):
      .verifier(NonComplianceReportBody.VerifierMetadata(evidence, authorizationRequest: authorizationRequest(from: evidence.authorizationRequestJwt)))
    case .issuer(let evidence):
      .issuer(NonComplianceReportBody.IssuerMetadata(evidence, for: report.type))
    }
  }

  private func authorizationRequest(from rawData: String?) -> AuthorizationRequest? {
    guard let data = rawData?.data(using: .utf8) else { return nil }

    if let jws = try? jwsDecoder.decode(AuthorizationRequestJWT.self, from: data) {
      return jws.payload
    }

    return try? JSONDecoder().decode(AuthorizationRequest.self, from: data)
  }
}
