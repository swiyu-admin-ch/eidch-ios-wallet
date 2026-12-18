// swiftlint: disable implicitly_unwrapped_optional force_unwrapping force_try
import BITNetworking
import FactoryKit
import XCTest
@testable import BITActivity
@testable import BITAppAttestation
@testable import BITAppAuth
@testable import BITJWT
@testable import BITLocalAuthentication
@testable import BITNonCompliance
@testable import BITOpenID
@testable import BITTestingCore

// MARK: - NonComplianceRepositoryTests

final class NonComplianceRepositoryTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    Container.shared.reset()
    registerMocks()
    repository = NonComplianceRepository()
    success()

    NetworkContainer.shared.reset()
    NetworkContainer.shared.stubClosure.register {
      { _ in .immediate }
    }
  }

  func testCreate_success() async throws {
    mockResponse(code: 200)

    try await repository.create(reportMock)

    XCTAssertEqual(proofOfPossessionGeneratorSpy.callAsFunctionForAudienceChallengeClientAttestationEncoderReceivedArguments?.audience, baseURLMock.absoluteString)
    XCTAssertEqual(proofOfPossessionGeneratorSpy.callAsFunctionForAudienceChallengeClientAttestationEncoderReceivedArguments?.challenge, mockChallenge)
    XCTAssertEqual(attestationChallengeRepositorySpy.fetchFromReceivedEndpoint.map { URL(target: $0) }, URL(target: NonComplianceEndpoint.challenge))
    XCTAssertEqual(proofOfPossessionGeneratorSpy.callAsFunctionForAudienceChallengeClientAttestationEncoderReceivedArguments?.clientAttestation, clientAttestationMock)
  }

  func testCreate_fetchChallengeFails_throws() async throws {
    attestationChallengeRepositorySpy.fetchFromThrowableError = TestingError.error

    do {
      try await repository.create(reportMock)
      XCTFail("Expected error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
      XCTAssertEqual(proofOfPossessionGeneratorSpy.callAsFunctionForAudienceChallengeClientAttestationEncoderCallsCount, 0)
    }
  }

  func testCreate_generateProofOfPossessionsFails_throws() async throws {
    proofOfPossessionGeneratorSpy.callAsFunctionForAudienceChallengeClientAttestationEncoderThrowableError = TestingError.error

    do {
      try await repository.create(reportMock)
      XCTFail("Expected error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testCreate_serverError_throwsServerError() async throws {
    mockResponse(code: 500)

    do {
      try await repository.create(reportMock)
      XCTFail("Expected error")
    } catch {
      guard let error = error as? NetworkError else { return XCTFail("Expected NetworkError") }
      XCTAssertEqual(error.status, .internalServerError)
    }
  }

  func testFetchActorCompliance_isNonCompliant_success() async throws {
    Container.shared.jwsDecoder.register { self.ncTLSJwsDecoderMock }
    repository = NonComplianceRepository()
    mockResponse(code: 200, data: NonComplianceTrustListStatementJWT.Mock.rawJWSData)

    let result = try await repository.fetchActorCompliance(for: subjectDidMock)

    XCTAssertEqual(mapperSpy.mapDidCallsCount, 1)
    XCTAssertEqual(mapperSpy.mapDidReceivedDid, subjectDidMock)
    XCTAssertEqual(result.compliance, .notCompliant(NonComplianceTrustListStatementJWT.Mock.notCompliantReason))
    XCTAssertEqual(result.statement, NonComplianceTrustListStatementJWT.Mock.rawJWSData)
  }

  func testFetchActorCompliance_isNotListed_success() async throws {
    Container.shared.jwsDecoder.register { self.ncTLSJwsDecoderMock }
    repository = NonComplianceRepository()
    mockResponse(code: 200, data: NonComplianceTrustListStatementJWT.Mock.rawJWSData)
    let notListedDid = "did:example:notlisted"

    let result = try await repository.fetchActorCompliance(for: notListedDid)

    XCTAssertEqual(result.compliance, .compliant)
    XCTAssertEqual(result.statement, NonComplianceTrustListStatementJWT.Mock.rawJWSData)
  }

  func testFetchActorCompliance_emptyList_success() async throws {
    Container.shared.jwsDecoder.register { self.ncTLSJwsDecoderMock }
    repository = NonComplianceRepository()
    ncTLSJwsDecoderMock.jwt = emptyNonComplianceTrustListStatementMock.payload
    mockResponse(code: 200, data: NonComplianceTrustListStatementJWT.Mock.rawJWSData)
    let notListedDid = "did:example:notlisted"

    let result = try await repository.fetchActorCompliance(for: notListedDid)

    XCTAssertEqual(result.compliance, .compliant)
    XCTAssertEqual(result.statement, NonComplianceTrustListStatementJWT.Mock.rawJWSData)
  }

  func testFetchActorCompliance_urlMapperThrows_throws() async throws {
    Container.shared.jwsDecoder.register { self.ncTLSJwsDecoderMock }
    repository = NonComplianceRepository()
    mockResponse(code: 200, data: NonComplianceTrustListStatementJWT.Mock.rawJWSData)
    mapperSpy.mapDidThrowableError = TestingError.error

    await XCTAssertThrowsErrorAsync(try await repository.fetchActorCompliance(for: subjectDidMock)) { error in
      XCTAssertEqual(error as? TestingError, .error)
      XCTAssertEqual(trustStatementValidatorSpy.validateForCallsCount, 0)
    }
  }

  func testFetchActorCompliance_trustStatementValidatorThrows_throws() async throws {
    Container.shared.jwsDecoder.register { self.ncTLSJwsDecoderMock }
    repository = NonComplianceRepository()
    mockResponse(code: 200, data: NonComplianceTrustListStatementJWT.Mock.rawJWSData)
    trustStatementValidatorSpy.validateThrowingError = TestingError.error

    await XCTAssertThrowsErrorAsync(try await repository.fetchActorCompliance(for: subjectDidMock)) { error in
      XCTAssertEqual(error as? TestingError, .error)
      XCTAssertEqual(trustStatementValidatorSpy.validateCallsCount, 1)
    }
  }

  // MARK: Private

  private var repository: NonComplianceRepository!

  private let reportMock = NonComplianceReport.Mock.verifier
  private let baseURLMock = URL(string: "some://url")!
  private let clientAttestationMock = ClientAttestationJWT.Mock.sample
  private let clientAttestationProofOfPossessionMock = ClientAttestationProofOfPossession.Mock.sample
  private let subjectDidMock = "did:example:verifier1"
  private let trustRegistryURLMock = URL(string: "https://example.com")
  private let nonComplianceTrustListStatementMock = NonComplianceTrustListStatementJWT.Mock.sample
  private let emptyNonComplianceTrustListStatementMock = NonComplianceTrustListStatementJWT.Mock.empty
  private let authorizationRequestJWTMock = AuthorizationRequestJWS.Mock.sample

  private var proofOfPossessionGeneratorSpy: ProofOfPossessionGeneratorProtocolSpy!
  private var attestationChallengeRepositorySpy: AttestationChallengeRepositoryProtocolSpy!
  private let mockChallenge = "mock_challenge"
  private var clientAttestationRepositorySpy: ClientAttestationRepositoryProtocolSpy!
  private var mapperSpy: TrustRegistryUrlMapperProtocolSpy!
  private var authorizationRequestJwsDecoderMock: JWSDecoderMock<AuthorizationRequestJWT>!
  private var ncTLSJwsDecoderMock: JWSDecoderMock<NonComplianceTrustListStatementJWT>!
  private var trustStatementValidatorSpy: TrustStatementValidatorProtocolSpy<NonComplianceTrustListStatementJWT>!
  private var userSession: SessionSpy!
  private var userContext: LAContextProtocolSpy!

  private func registerMocks() {
    let proofOfPossessionGeneratorSpy = ProofOfPossessionGeneratorProtocolSpy()
    let attestationChallengeRepositorySpy = AttestationChallengeRepositoryProtocolSpy()
    let clientAttestationRepositorySpy = ClientAttestationRepositoryProtocolSpy()
    let mapperSpy = TrustRegistryUrlMapperProtocolSpy()
    let authorizationRequestJwsDecoderMock = JWSDecoderMock<AuthorizationRequestJWT>(
      jwt: authorizationRequestJWTMock.payload,
      rawPayload: authorizationRequestJWTMock.rawPayload,
      expectedInput: PresentationActivityEvidence.Mock.authorizationRequestJwt)
    let ncTLSJwsDecoderMock = JWSDecoderMock<NonComplianceTrustListStatementJWT>(
      jwt: nonComplianceTrustListStatementMock.payload,
      rawPayload: nonComplianceTrustListStatementMock.rawPayload,
      expectedInput: NonComplianceTrustListStatementJWT.Mock.rawJWS)
    let trustStatementValidatorSpy = TrustStatementValidatorProtocolSpy<NonComplianceTrustListStatementJWT>()
    let userSession = SessionSpy()
    let userContext = LAContextProtocolSpy()
    let baseURLMock = baseURLMock

    userSession.isLoggedIn = true
    userSession.context = userContext

    self.proofOfPossessionGeneratorSpy = proofOfPossessionGeneratorSpy
    self.attestationChallengeRepositorySpy = attestationChallengeRepositorySpy
    self.clientAttestationRepositorySpy = clientAttestationRepositorySpy
    self.mapperSpy = mapperSpy
    self.authorizationRequestJwsDecoderMock = authorizationRequestJwsDecoderMock
    self.ncTLSJwsDecoderMock = ncTLSJwsDecoderMock
    self.trustStatementValidatorSpy = trustStatementValidatorSpy
    self.userSession = userSession
    self.userContext = userContext

    Container.shared.proofOfPossessionGenerator.register { proofOfPossessionGeneratorSpy }
    Container.shared.attestationChallengeRepository.register { attestationChallengeRepositorySpy }
    Container.shared.clientAttestationRepository.register { clientAttestationRepositorySpy }
    Container.shared.trustRegistryUrlMapper.register { mapperSpy }
    Container.shared.jwsDecoder.register { authorizationRequestJwsDecoderMock }
    Container.shared.trustStatementValidator.register { trustStatementValidatorSpy }
    Container.shared.nonComplianceBaseURL.register { baseURLMock }
    Container.shared.userSession.register { userSession }
  }

  private func success() {
    proofOfPossessionGeneratorSpy.callAsFunctionForAudienceChallengeClientAttestationEncoderReturnValue = clientAttestationProofOfPossessionMock
    attestationChallengeRepositorySpy.fetchFromReturnValue = mockChallenge
    clientAttestationRepositorySpy.getUsingReturnValue = clientAttestationMock
    mapperSpy.mapDidReturnValue = trustRegistryURLMock
  }

  private func mockResponse(code: Int, data: Data = Data()) {
    NetworkContainer.shared.endpointClosure.register {
      .networkResponse(code, data)
    }
  }
}
