// swiftlint:disable implicitly_unwrapped_optional force_unwrapping force_try
import BITActivity
import BITCredential
import BITNonCompliance
import BITOpenID
import FactoryKit
import XCTest
@testable import BITInvitation
@testable import BITJWT
@testable import BITPresentation
@testable import BITTestingCore

// MARK: - StartProximityEngagementUseCaseTests

@MainActor
final class StartProximityEngagementUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()
    registerMocks()
  }

  override func tearDown() async throws {
    Container.shared.reset()
    try await super.tearDown()
  }

  func testCallAsFunction_emitsQrCode_andCallsRepository() async throws {
    proximityPresentationRepository.startEngagementReturnValue = .just(.qrCode("qr-code"))

    useCase = StartProximityEngagementUseCase()

    try await useCase().collectAndAssertEquals([.qrCode("qr-code")])

    XCTAssertTrue(proximityPresentationRepository.startEngagementCalled)
    XCTAssertFalse(proximityPresentationRepository.startEngagementReverseQrCodeCalled)
  }

  func testCallAsFunction_withQrCode_callsRepository() async throws {
    proximityPresentationRepository.startEngagementReverseQrCodeReturnValue = try .just(
      .request(authorizationRequest: XCTUnwrap(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8)), origin: validOrigin))

    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []

    useCase = StartProximityEngagementUseCase()

    let events = try await useCase(qrCode: "qr-code").collect()
    XCTAssert(events.count == 1)
    if case .request = events.first {
      XCTAssertTrue(proximityPresentationRepository.startEngagementReverseQrCodeCalled)
      XCTAssertFalse(proximityPresentationRepository.startEngagementCalled)
      XCTAssertEqual(proximityPresentationRepository.startEngagementReverseQrCodeReceivedQrCode, "qr-code")
    } else {
      XCTFail("unexpected event")
    }
  }

  func testCallAsFunction_returnsCompatibleCredentials() async throws {
    proximityPresentationRepository.startEngagementReturnValue = try .just(
      .request(authorizationRequest: XCTUnwrap(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8)), origin: validOrigin))

    try await assert_returns_compatible_credentials {
      useCase()
    }

    XCTAssertEqual(proximityPresentationRepository.startEngagementCallsCount, 1)
  }

  func testCallAsFunction_withQrCode_returns_compatible_credentials() async throws {
    proximityPresentationRepository.startEngagementReverseQrCodeReturnValue = try .just(
      .request(authorizationRequest: XCTUnwrap(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8)), origin: validOrigin))

    try await assert_returns_compatible_credentials {
      useCase(qrCode: "qr-code")
    }

    XCTAssertEqual(proximityPresentationRepository.startEngagementReverseQrCodeCallsCount, 1)
  }

  func testCallAsFunction_decodesJwt() async throws {
    let requestString = try XCTUnwrap(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8))
    proximityPresentationRepository.startEngagementReturnValue = try .just(
      .request(authorizationRequest: XCTUnwrap(requestString), origin: validOrigin))

    try await assert_decodesJwt(requestString: requestString) {
      useCase()
    }

    XCTAssertEqual(proximityPresentationRepository.startEngagementCallsCount, 1)
  }

  func testCallAsFunction_withQrCode_decodesJwt() async throws {
    let requestString = try XCTUnwrap(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8))
    proximityPresentationRepository.startEngagementReverseQrCodeReturnValue = try .just(
      .request(authorizationRequest: XCTUnwrap(requestString), origin: validOrigin))

    try await assert_decodesJwt(requestString: requestString) {
      useCase(qrCode: "qr-code")
    }

    XCTAssertEqual(proximityPresentationRepository.startEngagementReverseQrCodeCallsCount, 1)
  }

  func testCallAsFunction_throwsInvalidPayload_whenJwtDecodingFails() async throws {
    jwsDecoderSpy.throwingError = TestingError.error
    let decoder = try XCTUnwrap(jwsDecoderSpy)
    Container.shared.jwsDecoder.register { decoder }
    proximityPresentationRepository.startEngagementReturnValue = .just(.request(authorizationRequest: "not-a-valid-jwt", origin: nil))
    useCase = StartProximityEngagementUseCase()

    do {
      _ = try await useCase().collect()
      XCTFail("Expected callAsFunction to throw")
    } catch {
      XCTAssertEqual(error as? StartProximityEngagementUseCaseError, .invalidRequest("invalid_request"))
    }
  }

  func testCallAsFunction_callsAuthorizationRequestValidatorForProximity() async throws {
    proximityPresentationRepository.startEngagementReturnValue = try .just(
      .request(authorizationRequest: XCTUnwrap(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8)), origin: validOrigin))
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []
    useCase = StartProximityEngagementUseCase()

    _ = try await useCase().collect()

    XCTAssertEqual(authorizationRequestValidatorSpy.validateTransportCallsCount, 1)
    XCTAssertEqual(authorizationRequestValidatorSpy.validateTransportReceivedArguments?.transport, .proximity)
  }

  func testCallAsFunction_setsTrustedCheckAppContext() async throws {
    proximityPresentationRepository.startEngagementReturnValue = try .just(
      .request(authorizationRequest: XCTUnwrap(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8)), origin: validOrigin))
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []
    useCase = StartProximityEngagementUseCase()

    let events = try await useCase().collect()
    guard case .request(let context) = events.first else {
      return XCTFail("Expected .request event")
    }
    XCTAssertEqual(context.isCheckApp, true)
    XCTAssertEqual(context.actorCompliance, .compliant)
    XCTAssertFalse(proximityPresentationRepository.declineCalled)
  }

  func testCallAsFunction_throwsInvalidRequest_whenAuthorizationRequestValidationFails() async throws {
    proximityPresentationRepository.startEngagementReturnValue = try .just(
      .request(authorizationRequest: XCTUnwrap(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8)), origin: validOrigin))
    authorizationRequestValidatorSpy.validateTransportThrowableError = TestingError.error
    useCase = StartProximityEngagementUseCase()

    do {
      _ = try await useCase().collect()
      XCTFail("Expected callAsFunction to throw")
    } catch {
      XCTAssertEqual(error as? StartProximityEngagementUseCaseError, .invalidRequest("invalid_request"))
    }
    XCTAssertEqual(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount, 0)
  }

  func testCallAsFunction_throwsInvalidOrigin_andDeclines_whenOriginIsNil() async throws {
    proximityPresentationRepository.startEngagementReturnValue = try .just(
      .request(authorizationRequest: XCTUnwrap(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8)), origin: nil))
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []
    useCase = StartProximityEngagementUseCase()

    do {
      _ = try await useCase().collect()
      XCTFail("Expected callAsFunction to throw")
    } catch {
      XCTAssertEqual(error as? StartProximityEngagementUseCaseError, .invalidRequest("invalid_request"))
    }

    XCTAssertTrue(proximityPresentationRepository.declineCalled)
    XCTAssertEqual(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount, 0)
  }

  func testCallAsFunction_throwsInvalidOrigin_andDeclines_whenOriginNotInExpectedOrigins() async throws {
    proximityPresentationRepository.startEngagementReturnValue = try .just(
      .request(authorizationRequest: XCTUnwrap(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8)), origin: "https://malicious.example"))
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []
    useCase = StartProximityEngagementUseCase()

    do {
      _ = try await useCase().collect()
      XCTFail("Expected callAsFunction to throw")
    } catch {
      XCTAssertEqual(error as? StartProximityEngagementUseCaseError, .invalidRequest("invalid_request"))
    }

    XCTAssertTrue(proximityPresentationRepository.declineCalled)
    XCTAssertEqual(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount, 0)
  }

  func testCallAsFunction_throwsInvalidOrigin_andDeclines_whenExpectedOriginsAbsent() async throws {
    // The network authorization request (`sampleJWT`) carries no `expected_origins`, so any origin must be rejected.
    Container.shared.jwsDecoder.register {
      JWSDecoderMock<AuthorizationRequestJWT>(jwt: AuthorizationRequestJWS.Mock.sampleJWT, rawPayload: "rawPayload")
    }
    proximityPresentationRepository.startEngagementReturnValue = try .just(
      .request(authorizationRequest: XCTUnwrap(String(data: AuthorizationRequestJWS.Mock.sampleData, encoding: .utf8)), origin: validOrigin))
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []
    useCase = StartProximityEngagementUseCase()

    do {
      _ = try await useCase().collect()
      XCTFail("Expected callAsFunction to throw")
    } catch {
      XCTAssertEqual(error as? StartProximityEngagementUseCaseError, .invalidRequest("invalid_request"))
    }

    XCTAssertTrue(proximityPresentationRepository.declineCalled)
    XCTAssertEqual(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount, 0)
  }

  // MARK: Private

  /// Matches the single entry in `expected_origins` of the `authorization-request-dc-api-proximity` fixture.
  private let validOrigin = "iso18013-5://test"

  private var proximityPresentationRepository: ProximityPresentationRepositoryProtocolSpy!
  private var getCompatibleCredentialsUseCaseSpy: GetCompatibleCredentialsUseCaseProtocolSpy!
  private var jwsDecoderSpy: JWSDecoderMock<AuthorizationRequestJWT>!
  private var authorizationRequestValidatorSpy: AuthorizationRequestValidatorProtocolSpy!
  private var useCase: StartProximityEngagementUseCase!

  private func assert_returns_compatible_credentials(stream: () -> AsyncThrowingStream<ProximityEngagementEvent, Error>) async throws {
    let mockCredentials = [CompatibleCredential.Mock.BIT]
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = mockCredentials

    useCase = StartProximityEngagementUseCase()

    let events = try await stream().collect()

    if case .request(let request) = events.first {
      XCTAssertEqual(request.transport, .proximity)
      XCTAssertEqual(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount, 1)
      XCTAssertEqual(request.compatibleCredentials, mockCredentials)
    } else {
      XCTFail("unexpected event")
    }
  }

  private func assert_decodesJwt(
    requestString: String,
    stream: () -> AsyncThrowingStream<ProximityEngagementEvent, Error>) async throws
  {
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []

    let decoder = JWSDecoderMock<AuthorizationRequestJWT>(
      jwt: AuthorizationRequestJWS.Mock.sampleProximityDcApiJWT.payload,
      rawPayload: "rawPayload",
      expectedInput: requestString)

    Container.shared.jwsDecoder.register { decoder }

    useCase = StartProximityEngagementUseCase()

    let events = try await stream().collect()

    let first = try XCTUnwrap(events.first)

    guard case .request = first else {
      return XCTFail("Expected .request, got \(first)")
    }
  }

  private func registerMocks() {
    let proximityPresentationRepository = ProximityPresentationRepositoryProtocolSpy()
    self.proximityPresentationRepository = proximityPresentationRepository
    let getCompatibleCredentialsUseCaseSpy = GetCompatibleCredentialsUseCaseProtocolSpy()
    self.getCompatibleCredentialsUseCaseSpy = getCompatibleCredentialsUseCaseSpy
    let jwsDecoderSpy = JWSDecoderMock<AuthorizationRequestJWT>(jwt: AuthorizationRequestJWS.Mock.sampleProximityDcApi.payload, rawPayload: "rawPayload")
    self.jwsDecoderSpy = jwsDecoderSpy
    let authorizationRequestValidatorSpy = AuthorizationRequestValidatorProtocolSpy()
    self.authorizationRequestValidatorSpy = authorizationRequestValidatorSpy

    Container.shared.proximityPresentationRepository.register { proximityPresentationRepository }
    Container.shared.getCompatibleCredentialsUseCase.register { getCompatibleCredentialsUseCaseSpy }
    Container.shared.jwsDecoder.register { jwsDecoderSpy }
    Container.shared.authorizationRequestValidator.register { authorizationRequestValidatorSpy }
  }
}
