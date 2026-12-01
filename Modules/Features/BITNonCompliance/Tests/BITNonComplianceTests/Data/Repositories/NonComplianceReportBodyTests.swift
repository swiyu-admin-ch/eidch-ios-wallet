import BITActivity
import BITNetworking
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAppAttestation
@testable import BITAppAuth
@testable import BITJWT
@testable import BITLocalAuthentication
@testable import BITNonCompliance
@testable import BITOpenID
@testable import BITTestingCore

@Suite(.container)
struct NonComplianceReportBodyTests {

  // MARK: Lifecycle

  init() throws {
    let baseURL = try #require(URL(string: "some://url"))
    let jwsDecoder = JWSDecoderMock<AuthorizationRequestJWT>(jwt: Self.authorizationRequestJwtMock, rawPayload: "rawPayload")
    Container.shared.jwsDecoder.register { jwsDecoder }
    Container.shared.preferredUserLanguageCodes.register { [Self.languageMock] }
    Container.shared.nonComplianceBaseURL.register { baseURL }

    let proofOfPossessionGenerator = ProofOfPossessionGeneratorProtocolSpy()
    proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderReturnValue = ClientAttestationProofOfPossession.Mock.sample
    self.proofOfPossessionGenerator = proofOfPossessionGenerator
    Container.shared.proofOfPossessionGenerator.register { proofOfPossessionGenerator }

    let attestationChallengeRepository = AttestationChallengeRepositoryProtocolSpy()
    attestationChallengeRepository.fetchFromReturnValue = "challenge"
    Container.shared.attestationChallengeRepository.register { attestationChallengeRepository }

    let clientAttestationRepository = ClientAttestationRepositoryProtocolSpy()
    clientAttestationRepository.getUsingReturnValue = ClientAttestationJWT.Mock.sample
    Container.shared.clientAttestationRepository.register { clientAttestationRepository }

    let userSession = SessionSpy()
    userSession.isLoggedIn = true
    userSession.context = LAContextProtocolSpy()
    Container.shared.userSession.register { userSession }

    NetworkContainer.shared.reset()
    NetworkContainer.shared.stubClosure.register { { _ in .immediate } }
    NetworkContainer.shared.endpointClosure.register { .networkResponse(200, Data()) }

    repository = NonComplianceRepository()
  }

  // MARK: Internal

  @Test
  func create_anyReport_carriesTheReportersTextAndTheAppLanguage() async throws {
    let body = try await sentBody(for: makeReport(type: .excessiveDataRequest, evidence: .verifier(verifierEvidenceMock)))

    #expect(body.type == .excessiveDataRequest)
    #expect(body.description == Self.descriptionMock)
    #expect(body.context == Self.contextMock)
    #expect(body.email == Self.emailMock)
    #expect(body.language == Self.languageMock)
  }

  @Test
  func create_verifierReportWithASignedRequest_identifiesTheVerifierFromTheAuthorizationRequest() async throws {
    let body = try await sentBody(for: makeReport(type: .falseIdentityVerifier, evidence: .verifier(verifierEvidenceMock)))

    let metadata = try #require(verifierMetadata(of: body))
    #expect(metadata.verifierDid == Self.authorizationRequestJwtMock.clientIdentifier.clientId)
    #expect(metadata.verifierUrl == Self.authorizationRequestJwtMock.responseUri?.absoluteString)
    #expect(metadata.presentationActionCreatedAt == Self.createdAtMock)
    #expect(metadata.presentedCredentialIssuerDid == Self.issuerDidMock)
    #expect(metadata.authorizationRequestJwt == Self.requestJwtMock)
  }

  @Test
  func create_verifierReportWithAPlainAuthorizationRequest_identifiesTheVerifierFromTheJson() async throws {
    let plainAuthorizationRequest = try #require(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8))
    var decoder = JWSDecoderMock<AuthorizationRequestJWT>(jwt: Self.authorizationRequestJwtMock, rawPayload: "rawPayload")
    decoder.throwingError = TestingError.error
    let failingDecoder = decoder
    Container.shared.jwsDecoder.register { failingDecoder }

    let evidence = PresentationActivityEvidence(
      authorizationRequestJwt: plainAuthorizationRequest,
      createdAt: Self.createdAtMock,
      presentedCredentialIssuerDid: Self.issuerDidMock)
    let body = try await sentBody(for: makeReport(type: .excessiveDataRequest, evidence: .verifier(evidence)), using: NonComplianceRepository())

    let metadata = try #require(verifierMetadata(of: body))
    let expected = AuthorizationRequestJWS.Mock.sample.payload
    #expect(metadata.verifierDid == expected.clientIdentifier.clientId)
    #expect(metadata.verifierUrl == expected.responseUri?.absoluteString)
    #expect(metadata.authorizationRequestJwt == plainAuthorizationRequest)
  }

  @Test
  func create_verifierReportWithoutARetainedRequest_stillReportsWhatIsKnown() async throws {
    let evidence = PresentationActivityEvidence(
      authorizationRequestJwt: nil,
      createdAt: Self.createdAtMock,
      presentedCredentialIssuerDid: Self.issuerDidMock)

    let body = try await sentBody(for: makeReport(type: .verificationNotRegistered, evidence: .verifier(evidence)))

    let metadata = try #require(verifierMetadata(of: body))
    #expect(metadata.verifierDid == nil)
    #expect(metadata.verifierUrl == nil)
    #expect(metadata.authorizationRequestJwt == nil)
    #expect(metadata.presentedCredentialIssuerDid == Self.issuerDidMock)
  }

  @Test(arguments: [
    NonComplianceReportType.falseIdentity,
    .dubiousCredentialIssuance,
    .sensitiveDataNotDeclared,
    .other,
  ])
  func create_issuerReportOtherThanIllegalContent_withholdsTheIssuedCredential(type: NonComplianceReportType) async throws {
    let body = try await sentBody(for: makeReport(type: type, evidence: .issuer(issuerEvidenceMock)))

    let metadata = try #require(issuerMetadata(of: body))
    #expect(metadata.vcIssued == nil)
    #expect(metadata.issuerDid == issuerEvidenceMock.issuerDid)
    #expect(metadata.issuerUrl == issuerEvidenceMock.issuerUrl)
    #expect(metadata.issuanceCreatedAt == issuerEvidenceMock.createdAt)
    #expect(metadata.signedMetadataJwt == issuerEvidenceMock.signedMetadataJwt)
    #expect(metadata.ocaBundle == issuerEvidenceMock.ocaBundle)
  }

  @Test
  func create_illegalContentReport_transmitsTheIssuedCredential() async throws {
    let body = try await sentBody(for: makeReport(type: .illegalContentOrPurpose, evidence: .issuer(issuerEvidenceMock)))

    #expect(try #require(issuerMetadata(of: body)).vcIssued == issuerEvidenceMock.issuedCredential)
  }

  @Test
  func create_verifierReport_encodesTheSchemaTheServiceExpects() async throws {
    let body = try await sentBody(for: makeReport(type: .excessiveDataRequest, evidence: .verifier(verifierEvidenceMock)))

    let json = try encodedJson(of: body)
    let metadata = try #require(json["metadata"] as? [String: Any])
    #expect(json["type"] as? String == "ExcessiveDataRequest")
    #expect(json["context"] as? String == Self.contextMock)
    #expect(metadata["presentation_request_jwt"] as? String == Self.requestJwtMock)
    #expect(metadata["presented_credential_issuer_did"] as? String == Self.issuerDidMock)
    #expect(metadata["presentation_action_created_at"] != nil)
    #expect(metadata["vc_issued"] == nil)
  }

  @Test
  func create_illegalContentReport_encodesTheSchemaTheServiceExpects() async throws {
    let body = try await sentBody(for: makeReport(type: .illegalContentOrPurpose, evidence: .issuer(issuerEvidenceMock)))

    let json = try encodedJson(of: body)
    let metadata = try #require(json["metadata"] as? [String: Any])
    #expect(json["type"] as? String == "IllegalContentOrPurpose")
    #expect(metadata["issuer_did"] as? String == issuerEvidenceMock.issuerDid)
    #expect(metadata["issuer_url"] as? String == issuerEvidenceMock.issuerUrl)
    #expect(metadata["signed_metadata_jwt"] as? String == issuerEvidenceMock.signedMetadataJwt)
    #expect(metadata["oca_bundle"] as? String == issuerEvidenceMock.ocaBundle)
    #expect(metadata["vc_issued"] as? String == issuerEvidenceMock.issuedCredential)
    #expect(metadata["issuance_created_at"] != nil)
  }

  @Test
  func create_reportWithBlankOptionalText_sendsThemAsEmptyStrings() async throws {
    let report = NonComplianceReport(type: .other, description: "", context: "", email: "", evidence: .issuer(issuerEvidenceMock))

    let json = try encodedJson(of: await sentBody(for: report))

    #expect(json["description"] as? String == "")
    #expect(json["context"] as? String == "")
    #expect(json["email"] as? String == "")
  }

  // MARK: Private

  private static let createdAtMock = Date(timeIntervalSinceReferenceDate: 0)
  private static let issuerDidMock = "did:tdw:issuer"
  private static let requestJwtMock = "header.payload.signature"
  private static let descriptionMock = String(repeating: "x", count: 20)
  private static let contextMock = "https://some-verifier.ch"
  private static let emailMock = "email@example.org"
  private static let languageMock = "de"
  private static let authorizationRequestJwtMock = AuthorizationRequestJWS.Mock.sampleJWT

  private let verifierEvidenceMock = PresentationActivityEvidence(
    authorizationRequestJwt: requestJwtMock,
    createdAt: createdAtMock,
    presentedCredentialIssuerDid: issuerDidMock)
  private let issuerEvidenceMock = NonComplianceIssuerEvidence.Mock.default
  private let proofOfPossessionGenerator: ProofOfPossessionGeneratorProtocolSpy
  private let repository: NonComplianceRepository

  private func sentBody(for report: NonComplianceReport, using repository: NonComplianceRepository? = nil) async throws -> NonComplianceReportBody {
    try await (repository ?? self.repository).create(report)

    let signed = proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderReceivedArguments?.body
    return try #require(signed as? NonComplianceReportBody)
  }

  private func makeReport(type: NonComplianceReportType, evidence: NonComplianceReportEvidence) -> NonComplianceReport {
    NonComplianceReport(
      type: type,
      description: Self.descriptionMock,
      context: Self.contextMock,
      email: Self.emailMock,
      evidence: evidence)
  }

  private func verifierMetadata(of body: NonComplianceReportBody) -> NonComplianceReportBody.VerifierMetadata? {
    guard case .verifier(let metadata) = body.metadata else { return nil }
    return metadata
  }

  private func issuerMetadata(of body: NonComplianceReportBody) -> NonComplianceReportBody.IssuerMetadata? {
    guard case .issuer(let metadata) = body.metadata else { return nil }
    return metadata
  }

  private func encodedJson(of body: NonComplianceReportBody) throws -> [String: Any] {
    let data = try Container.shared.nonComplianceJsonEncoder().encode(body)
    return try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
  }
}
