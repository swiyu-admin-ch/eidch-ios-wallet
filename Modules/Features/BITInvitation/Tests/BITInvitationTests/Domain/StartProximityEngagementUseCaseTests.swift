// swiftlint:disable implicitly_unwrapped_optional force_unwrapping force_try
import BITActivity
import BITCredential
import BITNonCompliance
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITInvitation
@testable import BITJWT
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore

// MARK: - StartProximityEngagementUseCaseTests

@Suite(.container)
@MainActor
final class StartProximityEngagementUseCaseTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
  }

  // MARK: Internal

  @Test
  func callAsFunction_emitsQrCode_andCallsRepository() async throws {
    proximityPresentationRepository.startEngagementReturnValue = .just(.qrCode("qr-code"))

    useCase = StartProximityEngagementUseCase()

    let events = try await useCase().collect()
    #expect(events == [.qrCode("qr-code")])

    #expect(proximityPresentationRepository.startEngagementCalled)
    #expect(!proximityPresentationRepository.startEngagementReverseQrCodeCalled)
  }

  @Test
  func callAsFunction_withQrCode_callsRepository() async throws {
    proximityPresentationRepository.startEngagementReverseQrCodeReturnValue = .just(
      .request(authorizationRequest: sampleRequestString, origin: validOrigin))

    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []

    useCase = StartProximityEngagementUseCase()

    let events = try await useCase(qrCode: "qr-code").collect()
    #expect(events.count == 1)
    if case .request = events.first {
      #expect(proximityPresentationRepository.startEngagementReverseQrCodeCalled)
      #expect(!proximityPresentationRepository.startEngagementCalled)
      #expect(proximityPresentationRepository.startEngagementReverseQrCodeReceivedQrCode == "qr-code")
    } else {
      Issue.record("unexpected event")
    }
  }

  @Test
  func callAsFunction_returnsCompatibleCredentials() async throws {
    proximityPresentationRepository.startEngagementReturnValue = .just(
      .request(authorizationRequest: sampleRequestString, origin: validOrigin))

    try await assert_returns_compatible_credentials {
      useCase()
    }

    #expect(proximityPresentationRepository.startEngagementCallsCount == 1)
  }

  @Test
  func callAsFunction_withQrCode_returnsCompatibleCredentials() async throws {
    proximityPresentationRepository.startEngagementReverseQrCodeReturnValue = .just(
      .request(authorizationRequest: sampleRequestString, origin: validOrigin))

    try await assert_returns_compatible_credentials {
      useCase(qrCode: "qr-code")
    }

    #expect(proximityPresentationRepository.startEngagementReverseQrCodeCallsCount == 1)
  }

  @Test
  func callAsFunction_decodesJwt() async throws {
    proximityPresentationRepository.startEngagementReturnValue = .just(
      .request(authorizationRequest: sampleRequestString, origin: validOrigin))

    try await assert_decodesJwt {
      useCase()
    }

    #expect(proximityPresentationRepository.startEngagementCallsCount == 1)
  }

  @Test
  func callAsFunction_withQrCode_decodesJwt() async throws {
    proximityPresentationRepository.startEngagementReverseQrCodeReturnValue = .just(
      .request(authorizationRequest: sampleRequestString, origin: validOrigin))

    try await assert_decodesJwt {
      useCase(qrCode: "qr-code")
    }

    #expect(proximityPresentationRepository.startEngagementReverseQrCodeCallsCount == 1)
  }

  @Test
  func callAsFunction_throwsInvalidPayload_whenJwtDecodingFails() async throws {
    jwsDecoderSpy.throwingError = TestingError.error
    let decoder = try #require(jwsDecoderSpy)
    Container.shared.jwsDecoder.register { decoder }
    proximityPresentationRepository.startEngagementReturnValue = .just(.request(authorizationRequest: "not-a-valid-jwt", origin: nil))
    useCase = StartProximityEngagementUseCase()

    do {
      _ = try await useCase().collect()
      Issue.record("Expected callAsFunction to throw")
    } catch {
      #expect(error as? StartProximityEngagementUseCaseError == .invalidRequest("invalid_request"))
    }
  }

  @Test
  func callAsFunction_resolvesQueryForProximity() async throws {
    proximityPresentationRepository.startEngagementReturnValue = .just(
      .request(authorizationRequest: sampleRequestString, origin: validOrigin))
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []
    useCase = StartProximityEngagementUseCase()

    _ = try await useCase().collect()

    #expect(authorizationRequestServiceSpy.resolveQueryForTransportCallsCount == 1)
    #expect(authorizationRequestServiceSpy.resolveQueryForTransportReceivedArguments?.transport == .proximity)
  }

  @Test
  func callAsFunction_setsTrustedCheckAppContext() async throws {
    proximityPresentationRepository.startEngagementReturnValue = .just(
      .request(authorizationRequest: sampleRequestString, origin: validOrigin))
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []
    useCase = StartProximityEngagementUseCase()

    let events = try await useCase().collect()
    guard case .request(let context) = events.first else {
      Issue.record("Expected .request event")
      return
    }
    #expect(context.isCheckApp)
    #expect(context.hasVerifiedQuery)
    #expect(context.actorCompliance == .compliant)
    #expect(!proximityPresentationRepository.declineCalled)
  }

  @Test
  func callAsFunction_throwsInvalidRequest_whenAuthorizationRequestValidationFails() async throws {
    proximityPresentationRepository.startEngagementReturnValue = .just(
      .request(authorizationRequest: sampleRequestString, origin: validOrigin))
    authorizationRequestServiceSpy.resolveQueryForTransportThrowableError = TestingError.error
    useCase = StartProximityEngagementUseCase()

    do {
      _ = try await useCase().collect()
      Issue.record("Expected callAsFunction to throw")
    } catch {
      #expect(error as? StartProximityEngagementUseCaseError == .invalidRequest("invalid_request"))
    }
    #expect(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount == 0)
  }

  @Test
  func callAsFunction_throwsInvalidOrigin_andDeclines_whenOriginIsNil() async throws {
    proximityPresentationRepository.startEngagementReturnValue = .just(
      .request(authorizationRequest: sampleRequestString, origin: nil))
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []
    useCase = StartProximityEngagementUseCase()

    do {
      _ = try await useCase().collect()
      Issue.record("Expected callAsFunction to throw")
    } catch {
      #expect(error as? StartProximityEngagementUseCaseError == .invalidRequest("invalid_request"))
    }

    #expect(proximityPresentationRepository.declineCalled)
    #expect(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount == 0)
  }

  @Test
  func callAsFunction_throwsInvalidOrigin_andDeclines_whenOriginNotInExpectedOrigins() async throws {
    proximityPresentationRepository.startEngagementReturnValue = .just(
      .request(authorizationRequest: sampleRequestString, origin: "https://malicious.example"))
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []
    useCase = StartProximityEngagementUseCase()

    do {
      _ = try await useCase().collect()
      Issue.record("Expected callAsFunction to throw")
    } catch {
      #expect(error as? StartProximityEngagementUseCaseError == .invalidRequest("invalid_request"))
    }

    #expect(proximityPresentationRepository.declineCalled)
    #expect(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount == 0)
  }

  @Test
  func callAsFunction_throwsInvalidOrigin_andDeclines_whenExpectedOriginsAbsent() async throws {
    // The network authorization request (`sampleJWT`) carries no `expected_origins`, so any origin must be rejected.
    Container.shared.jwsDecoder.register {
      JWSDecoderMock<AuthorizationRequestJWT>(jwt: AuthorizationRequestJWS.Mock.sampleJWT, rawPayload: "rawPayload")
    }
    proximityPresentationRepository.startEngagementReturnValue = .just(
      .request(authorizationRequest: sampleRequestString, origin: validOrigin))
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []
    useCase = StartProximityEngagementUseCase()

    do {
      _ = try await useCase().collect()
      Issue.record("Expected callAsFunction to throw")
    } catch {
      #expect(error as? StartProximityEngagementUseCaseError == .invalidRequest("invalid_request"))
    }

    #expect(proximityPresentationRepository.declineCalled)
    #expect(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount == 0)
  }

  // MARK: Private

  /// Matches the single entry in `expected_origins` of the `authorization-request-dc-api-proximity` fixture.
  private let validOrigin = "iso18013-5://test"
  private let sampleRequestString = String(decoding: AuthorizationRequestJWS.Mock.sampleData, as: UTF8.self)

  private var proximityPresentationRepository: ProximityPresentationRepositoryProtocolSpy!
  private var getCompatibleCredentialsUseCaseSpy: GetCompatibleCredentialsUseCaseProtocolSpy!
  private var jwsDecoderSpy: JWSDecoderMock<AuthorizationRequestJWT>!
  private var authorizationRequestServiceSpy: AuthorizationRequestServiceProtocolSpy!
  private var useCase: StartProximityEngagementUseCase!

  private func assert_returns_compatible_credentials(stream: () -> AsyncThrowingStream<ProximityEngagementEvent, Error>) async throws {
    let mockCredentials = [CompatibleCredential.Mock.BIT]
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = mockCredentials

    useCase = StartProximityEngagementUseCase()

    let events = try await stream().collect()

    if case .request(let request) = events.first {
      #expect(request.transport == .proximity)
      #expect(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount == 1)
      #expect(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReceivedQuery == authorizationRequestServiceSpy.resolveQueryForTransportReturnValue)
      #expect(request.compatibleCredentials == mockCredentials)
    } else {
      Issue.record("unexpected event")
    }
  }

  private func assert_decodesJwt(stream: () -> AsyncThrowingStream<ProximityEngagementEvent, Error>) async throws {
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = []

    let decoder = JWSDecoderMock<AuthorizationRequestJWT>(
      jwt: AuthorizationRequestJWS.Mock.sampleProximityDcApiJWT.payload,
      rawPayload: "rawPayload",
      expectedInput: sampleRequestString)

    Container.shared.jwsDecoder.register { decoder }

    useCase = StartProximityEngagementUseCase()

    let events = try await stream().collect()

    let first = try #require(events.first)

    guard case .request = first else {
      Issue.record("Expected .request, got \(first)")
      return
    }
  }

  private func registerMocks() {
    let proximityPresentationRepository = ProximityPresentationRepositoryProtocolSpy()
    self.proximityPresentationRepository = proximityPresentationRepository
    let getCompatibleCredentialsUseCaseSpy = GetCompatibleCredentialsUseCaseProtocolSpy()
    self.getCompatibleCredentialsUseCaseSpy = getCompatibleCredentialsUseCaseSpy
    let jwsDecoderSpy = JWSDecoderMock<AuthorizationRequestJWT>(jwt: AuthorizationRequestJWS.Mock.sampleProximityDcApi.payload, rawPayload: "rawPayload")
    self.jwsDecoderSpy = jwsDecoderSpy
    let authorizationRequestServiceSpy = AuthorizationRequestServiceProtocolSpy()
    authorizationRequestServiceSpy.resolveQueryForTransportReturnValue = AuthorizationRequestJWS.Mock.sampleWithoutVerifiedQuery.payload.dcqlQuery
    self.authorizationRequestServiceSpy = authorizationRequestServiceSpy

    Container.shared.proximityPresentationRepository.register { proximityPresentationRepository }
    Container.shared.getCompatibleCredentialsUseCase.register { getCompatibleCredentialsUseCaseSpy }
    Container.shared.jwsDecoder.register { jwsDecoderSpy }
    Container.shared.authorizationRequestService.register { authorizationRequestServiceSpy }
  }
}
