import FactoryKit
import Foundation
import NavigatorUI
import Testing
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore
@testable import BITTheming

@MainActor
@Suite(.container)
struct NoCompatibleCredentialViewModelTests {

  // MARK: Lifecycle

  init() {
    let declinePresentationUseCase = DeclinePresentationUseCaseProtocolSpy()
    self.declinePresentationUseCase = declinePresentationUseCase

    Container.shared.preferredUserLanguageCodes.register { ["en"] }
    Container.shared.declinePresentationUseCase.register { declinePresentationUseCase }

    viewModel = NoCompatibleCredentialViewModel(context: context)
  }

  // MARK: Internal

  @Test
  func verifierDisplay_oneLanguage_returnsDisplayInLanguage() throws {
    #expect(viewModel.verifierDisplay.name == "entityName en-US")
    #expect(try String(data: #require(viewModel.verifierDisplay.logo), encoding: .utf8) == "EN_logoUri")
    #expect(viewModel.verifierDisplay.isCheckApp == context.isCheckApp)
  }

  @Test
  func declineRequest_success_declinesAndRecordsActivity() async throws {
    await viewModel.declineRequest(Navigator(configuration: NavigationConfiguration()))

    let arguments = try #require(declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityReceivedArguments)
    #expect(arguments.context == context)
    #expect(arguments.recordDeclinedActivity)
    #expect(viewModel.destination == nil)
  }

  @Test
  func declineRequest_noCompatibleCredential_declinesWithoutAPresentedItem() async throws {
    let context = AuthorizationRequestContext(authorizationRequestJWS: .Mock.sample, compatibleCredentials: [])
    let viewModel = NoCompatibleCredentialViewModel(context: context)

    await viewModel.declineRequest(Navigator(configuration: NavigationConfiguration()))

    let arguments = try #require(declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityReceivedArguments)
    #expect(arguments.context == context)
    #expect(arguments.context.selectedCredential == nil)
  }

  @Test
  func declineRequest_withRedirectUri_navigatesToResultStateView() async {
    let presentationResponse = PresentationResponse(redirectUri: redirectUri)
    declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityReturnValue = presentationResponse

    await viewModel.declineRequest(Navigator(configuration: NavigationConfiguration()))

    #expect(viewModel.destination == .result(.deny(presentationResponse), context))
  }

  @Test
  func declineRequest_invalidRedirectUri_presentsErrorView() async throws {
    declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityThrowableError = PresentationResponseValidationError.invalidRedirectUri

    await viewModel.declineRequest(Navigator(configuration: NavigationConfiguration()))

    guard case .error(let dataset, nil) = viewModel.destination else {
      Issue.record("Expected error destination")
      return
    }
    #expect(try #require(dataset.error as? PresentationResponseValidationError) == .invalidRedirectUri)
  }

  @Test
  func declineRequest_useCaseThrowsError_retry() async {
    declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityThrowableError = TestingError.error

    await viewModel.declineRequest(Navigator(configuration: NavigationConfiguration()))

    #expect(declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityCallsCount == 1)
  }

  // MARK: Private

  private let context = AuthorizationRequestContext.Mock.vcSdJwtSample
  private let redirectUri = URL(string: "https://verifier.ch")

  private let declinePresentationUseCase: DeclinePresentationUseCaseProtocolSpy

  private let viewModel: NoCompatibleCredentialViewModel
}
