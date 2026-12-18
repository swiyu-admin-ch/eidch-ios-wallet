import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCore
@testable import BITCredential
@testable import BITInvitation
@testable import BITNonCompliance
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore

// swiftlint:disable force_unwrapping

@Suite(.container)
struct FetchAuthorizationRequestUseCaseTests {

  // MARK: Lifecycle

  init() throws {
    let serviceSpy = AuthorizationRequestServiceProtocolSpy()
    self.serviceSpy = serviceSpy
    serviceSpy.fetchFromReturnValue = try (authorizationRequestJWSMock, #require(AuthorizationRequestJWS.Mock.sampleWithoutVerifiedQuery.payload.dcqlQuery), true)

    let getCompatibleCredentialsUseCaseSpy = GetCompatibleCredentialsUseCaseProtocolSpy()
    self.getCompatibleCredentialsUseCaseSpy = getCompatibleCredentialsUseCaseSpy
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = compatibleCredentialsMock

    let nonComplianceRepositorySpy = NonComplianceRepositoryProtocolSpy()
    self.nonComplianceRepositorySpy = nonComplianceRepositorySpy
    nonComplianceRepositorySpy.fetchActorComplianceForReturnValue = ActorComplianceResult(compliance: actorComplianceMock, statement: statementMock)

    let actorIdentityValidatorSpy = ActorIdentityValidatorProtocolSpy()
    self.actorIdentityValidatorSpy = actorIdentityValidatorSpy

    Container.shared.authorizationRequestService.register { serviceSpy }
    Container.shared.getCompatibleCredentialsUseCase.register { getCompatibleCredentialsUseCaseSpy }
    Container.shared.actorIdentityValidator.register { actorIdentityValidatorSpy }
    Container.shared.nonComplianceRepository.register { nonComplianceRepositorySpy }

    useCase = FetchAuthorizationRequestUseCase()
  }

  // MARK: Internal

  @Test
  func execute_authorizationRequestOneCredential_argumentsPassed() async throws {
    _ = try await useCase(url: urlMock)

    #expect(serviceSpy.fetchFromCallsCount == 1)
    #expect(serviceSpy.fetchFromReceivedUrl == urlMock)
    #expect(serviceSpy.declineUrlStateWithCallsCount == 0)

    #expect(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount == 1)
    #expect(
      getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReceivedQuery
        == serviceSpy.fetchFromReturnValue.query)

    #expect(actorIdentityValidatorSpy.validateForCallsCount == 1)
    #expect(actorIdentityValidatorSpy.validateForReceivedArguments?.identityTrustStatement == Self.authorizationRequestMock.payload.identityTrustStatement)
    #expect(actorIdentityValidatorSpy.validateForReceivedArguments?.actorDid == Self.authorizationRequestMock.payload.clientIdentifier.clientId)

    #expect(nonComplianceRepositorySpy.fetchActorComplianceForCallsCount == 1)
    #expect(
      nonComplianceRepositorySpy.fetchActorComplianceForReceivedSubjectDid
        == Self.authorizationRequestMock.payload.clientIdentifier.clientId)
  }

  @Test
  func execute_authorizationRequestWithClientIdPrefix_returnsContextWithVerifierInfo() async throws {
    let authorizationRequest = AuthorizationRequestJWS.Mock.clientIdDIDPrefix
    serviceSpy.fetchFromReturnValue.jws = authorizationRequest

    let context = try await useCase(url: urlMock)

    #expect(context.authorizationRequest == authorizationRequest.payload)
    #expect(context.compatibleCredentials == compatibleCredentialsMock)
    #expect(context.selectedCredential == compatibleCredentialsMock.first)
    #expect(!context.isCheckApp)
    #expect(context.actorCompliance == actorComplianceMock)
  }

  @Test
  func execute_authorizationRequestOneCredential_returnsContext() async throws {
    let context = try await useCase(url: urlMock)

    #expect(context.authorizationRequest == Self.authorizationRequestMock.payload)
    #expect(context.compatibleCredentials == compatibleCredentialsMock)
    #expect(context.selectedCredential == compatibleCredentialsMock.first)
    #expect(!context.isCheckApp)
    #expect(context.actorCompliance == actorComplianceMock)
    #expect(context.nonComplianceStatement == statementMock)
  }

  @Test(arguments: [true, false])
  func execute_usesQueryVerificationFromService(isVerified: Bool) async throws {
    serviceSpy.fetchFromReturnValue.hasVerifiedQuery = isVerified

    let context = try await useCase(url: urlMock)

    #expect(context.hasVerifiedQuery == isVerified)
    #expect(!serviceSpy.declineUrlStateWithCalled)
  }

  @Test
  func execute_authorizationRequestMultipleCredentials_argumentsPassed() async throws {
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = CompatibleCredential.Mock.array

    _ = try await useCase(url: urlMock)

    #expect(serviceSpy.fetchFromCallsCount == 1)
    #expect(serviceSpy.fetchFromReceivedUrl == urlMock)
    #expect(serviceSpy.declineUrlStateWithCallsCount == 0)

    #expect(getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingCallsCount == 1)
    #expect(
      getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReceivedQuery
        == serviceSpy.fetchFromReturnValue.query)

    #expect(nonComplianceRepositorySpy.fetchActorComplianceForCallsCount == 1)
    #expect(
      nonComplianceRepositorySpy.fetchActorComplianceForReceivedSubjectDid
        == Self.authorizationRequestMock.payload.clientIdentifier.clientId)
  }

  @Test
  func execute_authorizationRequestMultipleCredentials_returnsContext() async throws {
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingReturnValue = CompatibleCredential.Mock.array

    let context = try await useCase(url: urlMock)

    #expect(context.authorizationRequest == Self.authorizationRequestMock.payload)
    #expect(context.compatibleCredentials == CompatibleCredential.Mock.array)
    #expect(context.selectedCredential == nil)
    #expect(!context.isCheckApp)
    #expect(context.actorCompliance == actorComplianceMock)
  }

  @Test
  func execute_withoutActorIdentity_throwsUnverifiedActor() async throws {
    serviceSpy.fetchFromReturnValue.jws = .Mock.sampleWithoutIdentityTrustPayload

    await #expect(throws: FetchAuthorizationRequestUseCaseError.unverifiedActor()) {
      _ = try await useCase(url: urlMock)
    }

    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.error == .accessDenied)
    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.state == stateMock)
  }

  @Test
  func execute_invalidActorIdentity_throwsUnverifiedActor() async {
    actorIdentityValidatorSpy.validateForThrowableError = GovernanceError.unverifiedActor

    await #expect(throws: FetchAuthorizationRequestUseCaseError.unverifiedActor()) {
      _ = try await useCase(url: urlMock)
    }

    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.error == .accessDenied)
    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.state == stateMock)
  }

  @Test
  func execute_unknownActorRegistry_throwsUnknownRegistry() async {
    actorIdentityValidatorSpy.validateForThrowableError = GovernanceError.unknownRegistry

    await #expect(throws: FetchAuthorizationRequestUseCaseError.unknownRegistry()) {
      _ = try await useCase(url: urlMock)
    }

    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.error == .accessDenied)
    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.state == stateMock)
  }

  @Test
  func execute_fetchActorComplianceFails_returnsNotCompliantWithoutReason() async throws {
    nonComplianceRepositorySpy.fetchActorComplianceForThrowableError = TestingError.error

    let context = try await useCase(url: urlMock)

    #expect(context.actorCompliance == .notCompliant(nil))
    #expect(context.nonComplianceStatement == nil)
  }

  @Test
  func execute_serviceInvalidUrlError_throwsInvalidUrlError() async throws {
    serviceSpy.fetchFromThrowableError = AuthorizationRequestError.invalidRequestUrl

    await #expect(throws: FetchAuthorizationRequestUseCaseError.invalidUrl) {
      _ = try await useCase(url: urlMock)
    }
  }

  @Test
  func execute_serviceExpiredError_throwsExpiredError() async throws {
    serviceSpy.fetchFromThrowableError = AuthorizationRequestError.expired

    await #expect(throws: FetchAuthorizationRequestUseCaseError.expired) {
      _ = try await useCase(url: urlMock)
    }
  }

  @Test(arguments: [AuthorizationRequestDecodingError.missingDcqlQuery, .verifiedAndNotVerifiedQueryPresent])
  func execute_queryDecodingFails_preservesError(_ error: AuthorizationRequestDecodingError) async {
    serviceSpy.fetchFromThrowableError = error

    await #expect(throws: error) {
      _ = try await useCase(url: urlMock)
    }
    #expect(!serviceSpy.declineUrlStateWithCalled)
  }

  @Test
  func execute_serviceInvalidRequestError_declinesAndThrowsInvalidRequest() async throws {
    serviceSpy.fetchFromThrowableError = AuthorizationRequestError.invalid(
      responseURL: Self.authorizationRequestMock.payload.responseUri,
      state: stateMock,
      responseError: .invalidRequest)

    await #expect(throws: FetchAuthorizationRequestUseCaseError.invalidRequest("invalid_request")) {
      _ = try await useCase(url: urlMock)
    }

    #expect(
      serviceSpy.declineUrlStateWithReceivedArguments?.url == Self.authorizationRequestMock.payload.responseUri)
    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.error == .invalidRequest)
    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.state == stateMock)
  }

  @Test
  func execute_declineReturnsPresentationResponse_forwardsResponseWithError() async {
    let presentationResponse = PresentationResponse(redirectUri: URL(string: "https://verifier.ch"))
    serviceSpy.declineUrlStateWithReturnValue = presentationResponse
    serviceSpy.fetchFromThrowableError = AuthorizationRequestError.invalid(
      responseURL: Self.authorizationRequestMock.payload.responseUri,
      state: stateMock,
      responseError: .invalidRequest)

    await #expect(
      throws: FetchAuthorizationRequestUseCaseError.invalidRequest(
        "invalid_request",
        presentationResponse: presentationResponse))
    {
      _ = try await useCase(url: urlMock)
    }
  }

  @Test
  func execute_declineReturnsInvalidRedirectUri_throwsValidationError() async {
    serviceSpy.declineUrlStateWithThrowableError = PresentationResponseValidationError.invalidRedirectUri
    serviceSpy.fetchFromThrowableError = AuthorizationRequestError.invalid(
      responseURL: Self.authorizationRequestMock.payload.responseUri,
      state: stateMock,
      responseError: .invalidRequest)

    await #expect(throws: PresentationResponseValidationError.invalidRedirectUri) {
      _ = try await useCase(url: urlMock)
    }
  }

  @Test
  func
    execute_serviceTransactionDataNotSupportedError_declinesAndThrowsTransactionDataNotSupported()
    async throws
  {
    serviceSpy.fetchFromThrowableError =
      AuthorizationRequestError.transactionDataNotSupported(
        responseURL: Self.authorizationRequestMock.payload.responseUri,
        state: stateMock,
        responseError: .invalidRequest)

    await #expect(
      throws: FetchAuthorizationRequestUseCaseError.transactionDataNotSupported("invalid_request"))
    {
      _ = try await useCase(url: urlMock)
    }

    #expect(
      serviceSpy.declineUrlStateWithReceivedArguments?.url == Self.authorizationRequestMock.payload.responseUri)
    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.state == stateMock)
    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.error == .invalidRequest)
  }

  @Test
  func
    execute_serviceUnknownRegistryError_declinesAndThrowsUnknownRegistry()
    async throws
  {
    serviceSpy.fetchFromThrowableError =
      AuthorizationRequestError.unknownRegistry(
        responseURL: Self.authorizationRequestMock.payload.responseUri,
        state: stateMock,
        responseError: .invalidRequest)

    await #expect(throws: FetchAuthorizationRequestUseCaseError.unknownRegistry()) {
      _ = try await useCase(url: urlMock)
    }

    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.url == Self.authorizationRequestMock.payload.responseUri)
    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.state == stateMock)
    #expect(serviceSpy.declineUrlStateWithReceivedArguments?.error == .invalidRequest)
  }

  @Test
  func execute_serviceNotFoundError_throwsExpired() async throws {
    serviceSpy.fetchFromThrowableError = AuthorizationRequestError.expired

    await #expect(throws: FetchAuthorizationRequestUseCaseError.expired) {
      _ = try await useCase(url: urlMock)
    }
  }

  @Test
  func execute_serviceNotFoundError_throwsNotFound() async throws {
    serviceSpy.fetchFromThrowableError = AuthorizationRequestError.notFound

    await #expect(throws: FetchAuthorizationRequestUseCaseError.notFound) {
      _ = try await useCase(url: urlMock)
    }
  }

  @Test
  func execute_serviceNoInternetConnectionError_throwsNoInternetConnection() async throws {
    serviceSpy.fetchFromThrowableError = AuthorizationRequestError.noInternetConnection

    await #expect(throws: FetchAuthorizationRequestUseCaseError.noInternetConnection) {
      _ = try await useCase(url: urlMock)
    }
  }

  @Test
  func execute_serviceTestingError_throwsTestingError() async throws {
    serviceSpy.fetchFromThrowableError = TestingError.error

    await #expect(
      throws: FetchAuthorizationRequestUseCaseError.invalidRequest(
        TestingError.error.localizedDescription))
    {
      _ = try await useCase(url: urlMock)
    }
  }

  @Test
  func execute_getCompatibleCredentialsError_throwsError() async throws {
    getCompatibleCredentialsUseCaseSpy.callAsFunctionUsingThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase(url: urlMock)
    }
  }

  // MARK: Private

  private static let authorizationRequestMock = AuthorizationRequestJWS.Mock.sample

  private let urlMock = URL(string: "https://example.com")!
  private let stateMock = "1234"

  private let authorizationRequestJWSMock = AuthorizationRequestJWS.Mock.sample
  private let compatibleCredentialsMock: [CompatibleCredential] = [CompatibleCredential.Mock.BIT]
  private let actorComplianceMock = ActorCompliance.notCompliant(
    LocalizedDisplay(values: ["en": "reason EN"]))
  private let statementMock = Data("statement".utf8)

  private var serviceSpy: AuthorizationRequestServiceProtocolSpy
  private var getCompatibleCredentialsUseCaseSpy: GetCompatibleCredentialsUseCaseProtocolSpy
  private var actorIdentityValidatorSpy: ActorIdentityValidatorProtocolSpy
  private var nonComplianceRepositorySpy: NonComplianceRepositoryProtocolSpy

  private var useCase: FetchAuthorizationRequestUseCase
}
