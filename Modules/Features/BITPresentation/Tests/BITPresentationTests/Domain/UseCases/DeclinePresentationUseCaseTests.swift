import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity
@testable import BITCredential
@testable import BITNetworking
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore

// MARK: - DeclinePresentationUseCaseTests

@Suite(.container)
struct DeclinePresentationUseCaseTests {

  // MARK: Lifecycle

  init() {
    let authorizationRequestService = AuthorizationRequestServiceProtocolSpy()
    let proximityRepository = ProximityPresentationRepositoryProtocolSpy()
    let presentationRepository = PresentationRepositoryProtocolSpy()
    let activityRepository = ActivityRepositoryProtocolSpy()
    authorizationRequestService.declineUrlStateWithReturnValue = Self.redirect
    activityRepository.isActivityHistoryEnabledReturnValue = true

    Container.shared.authorizationRequestService.register { authorizationRequestService }
    Container.shared.proximityPresentationRepository.register { proximityRepository }
    Container.shared.presentationRepository.register { presentationRepository }
    Container.shared.activityRepository.register { activityRepository }

    self.authorizationRequestService = authorizationRequestService
    self.proximityRepository = proximityRepository
    self.presentationRepository = presentationRepository
    self.activityRepository = activityRepository
    useCase = DeclinePresentationUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_declinesTheRequest() async throws {
    let context = makeContext()

    let response = try await useCase(context: context)

    #expect(response == Self.redirect)
    #expect(authorizationRequestService.declineUrlStateWithCallsCount == 1)
    #expect(authorizationRequestService.declineUrlStateWithReceivedArguments?.url == context.authorizationRequest.responseUri)
    #expect(authorizationRequestService.declineUrlStateWithReceivedArguments?.error == .accessDenied)
    #expect(authorizationRequestService.declineUrlStateWithReceivedArguments?.state == "1234")
  }

  @Test
  func callAsFunction_recordsTheDeclinedPresentationOfTheItemShownOnConsent() async throws {
    let context = makeContext()

    _ = try await useCase(context: context)

    let presentedItem = try #require(credential.presentedItem)
    let presentation = try #require(presentationRepository.recordDeclineReceivedPresentation)
    #expect(presentationRepository.recordDeclineCallsCount == 1)
    #expect(presentation == PresentationRecord(
      id: presentation.id,
      verifierDid: context.authorizationRequest.clientIdentifier.clientId,
      batchItemIds: [presentedItem.id],
      requestObject: Data(context.authorizationRequestJWS.rawJWS.utf8)))
    #expect(!presentationRepository.countPresentationOfCalled)
    #expect(!presentationRepository.recordAcceptanceCalled)
  }

  @Test
  func callAsFunction_recordsTheComplianceStatementOfTheContext() async throws {
    let context = makeContext()
    context.nonComplianceStatement = Data("statement".utf8)

    _ = try await useCase(context: context)

    #expect(presentationRepository.recordDeclineReceivedPresentation?.complianceStatement == Data("statement".utf8))
  }

  @Test
  func callAsFunction_recordsAfterDeclining() async throws {
    let presentationRepository = presentationRepository
    authorizationRequestService.declineUrlStateWithClosure = { _, _, _ in
      #expect(!presentationRepository.recordDeclineCalled)
      return Self.redirect
    }

    _ = try await useCase(context: makeContext())

    #expect(authorizationRequestService.declineUrlStateWithCalled)
    #expect(presentationRepository.recordDeclineCallsCount == 1)
  }

  @Test
  func callAsFunction_historyDisabled_recordsNothing() async throws {
    activityRepository.isActivityHistoryEnabledReturnValue = false

    _ = try await useCase(context: makeContext())

    #expect(!presentationRepository.recordDeclineCalled)
  }

  @Test
  func callAsFunction_noCompatibleCredential_recordsNothing() async throws {
    let context = AuthorizationRequestContext(authorizationRequestJWS: .Mock.sample, compatibleCredentials: [])

    _ = try await useCase(context: context)

    #expect(authorizationRequestService.declineUrlStateWithCallsCount == 1)
    #expect(!presentationRepository.recordDeclineCalled)
  }

  @Test
  func callAsFunction_recordDeclinedActivityDisabled_recordsNothing() async throws {
    let response = try await useCase(context: makeContext(), recordDeclinedActivity: false)

    #expect(response == Self.redirect)
    #expect(authorizationRequestService.declineUrlStateWithCallsCount == 1)
    #expect(!presentationRepository.recordDeclineCalled)
  }

  @Test
  func callAsFunction_recordDeclinedActivityDisabledAndVerifierRejectsTheDecline_recordsNothing() async throws {
    authorizationRequestService.declineUrlStateWithThrowableError = NetworkError(status: .badRequest)

    await #expect(throws: NetworkError.self) {
      try await useCase(context: makeContext(), recordDeclinedActivity: false)
    }

    #expect(!presentationRepository.recordDeclineCalled)
  }

  @Test
  func callAsFunction_recordingFails_stillReturnsTheResponse() async throws {
    presentationRepository.recordDeclineThrowableError = TestingError.error

    let response = try await useCase(context: makeContext())

    #expect(response == Self.redirect)
  }

  @Test(arguments: [NetworkErrorStatus.hostnameNotFound, .noConnection, .timeout, .unknown(message: nil)])
  func callAsFunction_connectionError_recordsNothing(status: NetworkErrorStatus) async throws {
    authorizationRequestService.declineUrlStateWithThrowableError = NetworkError(status: status)

    await #expect(throws: NetworkError.self) {
      try await useCase(context: makeContext())
    }

    #expect(!presentationRepository.recordDeclineCalled)
  }

  @Test
  func callAsFunction_unexpectedError_recordsNothing() async throws {
    authorizationRequestService.declineUrlStateWithThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(context: makeContext())
    }

    #expect(!presentationRepository.recordDeclineCalled)
  }

  @Test
  func callAsFunction_verifierRejectsTheDecline_recordsIt() async throws {
    authorizationRequestService.declineUrlStateWithThrowableError = NetworkError(status: .badRequest)

    await #expect(throws: NetworkError.self) {
      try await useCase(context: makeContext())
    }

    #expect(presentationRepository.recordDeclineCallsCount == 1)
  }

  @Test
  func callAsFunction_invalidRedirect_recordsIt() async throws {
    authorizationRequestService.declineUrlStateWithThrowableError = PresentationResponseValidationError.invalidRedirectUri

    await #expect(throws: PresentationResponseValidationError.invalidRedirectUri) {
      try await useCase(context: makeContext())
    }

    #expect(presentationRepository.recordDeclineCallsCount == 1)
  }

  @Test
  func callAsFunction_proximity_declinesOverProximityAndRecordsIt() async throws {
    let response = try await useCase(context: makeContext(transport: .proximity))

    #expect(response == nil)
    #expect(proximityRepository.declineCalled)
    #expect(!authorizationRequestService.declineUrlStateWithCalled)
    #expect(presentationRepository.recordDeclineCallsCount == 1)
  }

  // MARK: Private

  private static let redirect = PresentationResponse(redirectUri: URL(string: "https://verifier.ch"))

  private let credential = CompatibleCredential.Mock.BIT
  private let authorizationRequestService: AuthorizationRequestServiceProtocolSpy
  private let proximityRepository: ProximityPresentationRepositoryProtocolSpy
  private let presentationRepository: PresentationRepositoryProtocolSpy
  private let activityRepository: ActivityRepositoryProtocolSpy
  private let useCase: DeclinePresentationUseCase

  private func makeContext(transport: PresentationTransport = .network) -> AuthorizationRequestContext {
    let context = AuthorizationRequestContext(authorizationRequestJWS: .Mock.sample, compatibleCredentials: [credential], transport: transport)
    context.selectedCredential = credential
    return context
  }
}
