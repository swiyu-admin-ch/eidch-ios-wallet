import FactoryKit
import XCTest
@testable import BITAppAttestation
@testable import BITAppAuth
@testable import BITLocalAuthentication
@testable import BITNetworking
@testable import BITOTP
@testable import BITTestingCore

// swiftlint: disable implicitly_unwrapped_optional force_unwrapping

final class OTPRequestRepositoryTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()
    registerMocks()
    repository = OTPRequestRepository()
    createSuccessState()

    NetworkContainer.shared.reset()
    NetworkContainer.shared.stubClosure.register {
      { _ in .immediate }
    }
  }

  override func tearDown() async throws {
    Container.shared.reset()
    NetworkContainer.shared.reset()
    try await super.tearDown()
  }

  func testRequestOTP_success() async throws {
    mockResponse(code: 200)

    try await repository.requestOTP(email: "user@example.admin.ch")

    XCTAssertEqual(clientAttestationRepository.getUsingCallsCount, 1)
    XCTAssertEqual(proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderCallsCount, 1)
    XCTAssertEqual(proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderReceivedArguments?.audience, otpServiceBaseUrl.absoluteString)
    XCTAssertEqual(proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderReceivedArguments?.challenge, mockChallenge)
    XCTAssertEqual(attestationServiceRepository.fetchChallengeCallsCount, 1)
  }

  func testRequestOTP_sessionMissing_throwsInvalidClientAttestation() async {
    userSession.isLoggedIn = false
    userSession.context = nil

    await assertThrowsOTPError(
      expectedError: .invalidClientAttestation,
      action: { try await self.repository.requestOTP(email: "user@example.admin.ch") })

    XCTAssertEqual(clientAttestationRepository.getUsingCallsCount, 0)
  }

  func testRequestOTP_clientAttestationFails_throwsInvalidClientAttestation() async {
    clientAttestationRepository.getUsingThrowableError = TestingError.error

    await assertThrowsOTPError(
      expectedError: .invalidClientAttestation,
      action: { try await self.repository.requestOTP(email: "user@example.admin.ch") })
  }

  func testRequestOTP_fetchChallengeFails_throwsInvalidClientAttestation() async {
    attestationServiceRepository.fetchChallengeThrowableError = TestingError.error

    await assertThrowsOTPError(
      expectedError: .invalidClientAttestation,
      action: { try await self.repository.requestOTP(email: "user@example.admin.ch") })

    XCTAssertEqual(proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderCallsCount, 0)
  }

  func testRequestOTP_generateProofOfPossessionFails_throwsInvalidClientAttestation() async {
    proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderThrowableError = TestingError.error

    await assertThrowsOTPError(
      expectedError: .invalidClientAttestation,
      action: { try await self.repository.requestOTP(email: "user@example.admin.ch") })
  }

  func testRequestOTP_forbidden_throwsForbiddenEmail() async {
    mockResponse(code: 403)

    await assertThrowsOTPError(
      expectedError: .forbiddenEmail,
      action: { try await self.repository.requestOTP(email: "user@example.admin.ch") })
  }

  func testRequestOTP_badRequest_throwsInvalidFormat() async {
    mockResponse(code: 400)

    await assertThrowsOTPError(
      expectedError: .invalidFormat,
      action: { try await self.repository.requestOTP(email: "user@example.admin.ch") })
  }

  func testRequestOTP_serviceDeactivated_throwsServiceDeactivated() async {
    mockResponse(code: 418)

    await assertThrowsOTPError(
      expectedError: .serviceDeactivated,
      action: { try await self.repository.requestOTP(email: "user@example.admin.ch") })
  }

  func testRequestOTP_internalServerError_throwsUnknown() async {
    mockResponse(code: 500)

    await assertThrowsOTPError(
      expectedError: .unknown,
      action: { try await self.repository.requestOTP(email: "user@example.admin.ch") })
  }

  func testVerifyOTP_success() async throws {
    mockResponse(code: 200)

    try await repository.verifyOTP(email: "user@example.admin.ch", code: "123456")

    XCTAssertEqual(clientAttestationRepository.getUsingCallsCount, 1)
    XCTAssertEqual(proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderCallsCount, 1)
    XCTAssertEqual(proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderReceivedArguments?.audience, otpServiceBaseUrl.absoluteString)
    XCTAssertEqual(proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderReceivedArguments?.challenge, mockChallenge)
    XCTAssertEqual(attestationServiceRepository.fetchChallengeCallsCount, 1)
  }

  func testVerifyOTP_fetchChallengeFails_throwsInvalidClientAttestation() async {
    attestationServiceRepository.fetchChallengeThrowableError = TestingError.error

    await assertThrowsOTPError(
      expectedError: .invalidClientAttestation,
      action: { try await self.repository.verifyOTP(email: "user@example.admin.ch", code: "123456") })

    XCTAssertEqual(proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderCallsCount, 0)
  }

  func testVerifyOTP_generateProofOfPossessionFails_throwsInvalidClientAttestation() async {
    proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderThrowableError = TestingError.error

    await assertThrowsOTPError(
      expectedError: .invalidClientAttestation,
      action: { try await self.repository.verifyOTP(email: "user@example.admin.ch", code: "123456") })
  }

  func testVerifyOTP_unauthorized_throwsInvalidClientAttestation() async {
    mockResponse(code: 401)

    await assertThrowsOTPError(
      expectedError: .invalidClientAttestation,
      action: { try await self.repository.verifyOTP(email: "user@example.admin.ch", code: "123456") })
  }

  func testVerifyOTP_gone_throwsOTPExpired() async {
    mockResponse(code: 410)

    await assertThrowsOTPError(
      expectedError: .otpExpired,
      action: { try await self.repository.verifyOTP(email: "user@example.admin.ch", code: "123456") })
  }

  func testVerifyOTP_forbidden_throwsInvalidFormat() async {
    mockResponse(code: 403)

    await assertThrowsOTPError(
      expectedError: .invalidFormat,
      action: { try await self.repository.verifyOTP(email: "user@example.admin.ch", code: "123456") })
  }

  func testVerifyOTP_badRequest_throwsUnknown() async {
    mockResponse(code: 400)

    await assertThrowsOTPError(
      expectedError: .unknown,
      action: { try await self.repository.verifyOTP(email: "user@example.admin.ch", code: "123456") })
  }

  func testVerifyOTP_tooManyRequests_throwsTooManyRequests() async {
    mockResponse(code: 429)

    await assertThrowsOTPError(
      expectedError: .tooManyRequests,
      action: { try await self.repository.verifyOTP(email: "user@example.admin.ch", code: "123456") })
  }

  func testVerifyOTP_serviceDeactivated_throwsServiceDeactivated() async {
    mockResponse(code: 418)

    await assertThrowsOTPError(
      expectedError: .serviceDeactivated,
      action: { try await self.repository.verifyOTP(email: "user@example.admin.ch", code: "123456") })
  }

  func testVerifyOTP_internalServerError_throwsUnknown() async {
    mockResponse(code: 500)

    await assertThrowsOTPError(
      expectedError: .unknown,
      action: { try await self.repository.verifyOTP(email: "user@example.admin.ch", code: "123456") })
  }

  // MARK: Private

  private let otpServiceBaseUrl = URL(string: "https://otp.example.admin.ch/api")!

  private var repository: OTPRequestRepository!
  private var clientAttestationRepository: ClientAttestationRepositoryProtocolSpy!
  private var proofOfPossessionGenerator: ProofOfPossessionGeneratorProtocolSpy!
  private var attestationServiceRepository: AttestationServiceRepositoryProtocolSpy!
  private let mockChallenge = "mock_challenge"
  private var userSession: SessionSpy!
  private var userContext: LAContextProtocolSpy!

  private func mockResponse(code: Int, data: Data = Data()) {
    NetworkContainer.shared.endpointClosure.register {
      .networkResponse(code, data)
    }
  }

  private func createSuccessState() {
    clientAttestationRepository.getUsingReturnValue = ClientAttestationJWT.Mock.sample
    proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderReturnValue = ClientAttestationProofOfPossession.Mock.sample
    attestationServiceRepository.fetchChallengeReturnValue = mockChallenge
  }

  private func registerMocks() {
    let clientAttestationRepository = ClientAttestationRepositoryProtocolSpy()
    let proofOfPossessionGenerator = ProofOfPossessionGeneratorProtocolSpy()
    let attestationServiceRepository = AttestationServiceRepositoryProtocolSpy()
    let userSession = SessionSpy()
    let userContext = LAContextProtocolSpy()
    let otpServiceBaseUrl = otpServiceBaseUrl

    userSession.isLoggedIn = true
    userSession.context = userContext

    self.clientAttestationRepository = clientAttestationRepository
    self.proofOfPossessionGenerator = proofOfPossessionGenerator
    self.attestationServiceRepository = attestationServiceRepository
    self.userSession = userSession
    self.userContext = userContext

    Container.shared.otpServiceBaseUrl.register { otpServiceBaseUrl }
    Container.shared.clientAttestationRepository.register { clientAttestationRepository }
    Container.shared.proofOfPossessionGenerator.register { proofOfPossessionGenerator }
    Container.shared.attestationServiceRepository.register { attestationServiceRepository }
    Container.shared.userSession.register { userSession }
  }

  private func assertThrowsOTPError(
    expectedError: OTPError,
    action: () async throws -> Void)
    async
  {
    do {
      try await action()
      XCTFail("Expected \(expectedError)")
    } catch let error as OTPError {
      XCTAssertEqual(error, expectedError)
    } catch {
      XCTFail("Expected OTPError.\(expectedError), got \(type(of: error))")
    }
  }
}

// swiftlint: enable implicitly_unwrapped_optional force_unwrapping
