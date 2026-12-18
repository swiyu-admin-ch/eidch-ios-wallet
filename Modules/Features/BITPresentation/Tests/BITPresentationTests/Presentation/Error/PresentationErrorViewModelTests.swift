import FactoryKit
import Foundation
import Testing
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore
@testable import BITTheming

@MainActor
@Suite(.container)
struct PresentationErrorViewModelTests {

  // MARK: Lifecycle

  init() {
    let declinePresentationUseCaseSpy = DeclinePresentationUseCaseProtocolSpy()
    self.declinePresentationUseCaseSpy = declinePresentationUseCaseSpy

    Container.shared.declinePresentationUseCase.register { declinePresentationUseCaseSpy }

    viewModel = PresentationErrorViewModel(dataset: Self.datasetMock, context: Self.contextMock)
  }

  // MARK: Internal

  @Test
  func decline_withContext_declinesWithoutRecordingActivityAndExposesRedirect() async throws {
    declinePresentationUseCaseSpy.callAsFunctionContextRecordDeclinedActivityReturnValue = Self.presentationResponse

    await viewModel.decline()

    let arguments = try #require(declinePresentationUseCaseSpy.callAsFunctionContextRecordDeclinedActivityReceivedArguments)
    #expect(declinePresentationUseCaseSpy.callAsFunctionContextRecordDeclinedActivityCallsCount == 1)
    #expect(arguments.context == Self.contextMock)
    #expect(!arguments.recordDeclinedActivity)

    #expect(viewModel.redirectUri == Self.redirectUri)
    #expect(viewModel.destination == nil)
  }

  @Test
  func decline_withoutContext_neverDeclines() async {
    let viewModel = PresentationErrorViewModel(dataset: Self.datasetMock, context: nil)

    await viewModel.decline()

    #expect(!declinePresentationUseCaseSpy.callAsFunctionContextRecordDeclinedActivityCalled)

    #expect(viewModel.redirectUri == nil)
    #expect(viewModel.destination == nil)
  }

  @Test
  func decline_invalidRedirect_presentsInvalidRedirect() async {
    declinePresentationUseCaseSpy.callAsFunctionContextRecordDeclinedActivityThrowableError = PresentationResponseValidationError.invalidRedirectUri

    await viewModel.decline()

    guard case .error(let dataset, nil) = viewModel.destination else {
      Issue.record("Expected the invalid redirect destination")
      return
    }
    #expect(dataset.error as? PresentationResponseValidationError == .invalidRedirectUri)

    #expect(viewModel.redirectUri == nil)
  }

  @Test
  func decline_useCaseThrowsError_doesNotExposeARedirect() async {
    declinePresentationUseCaseSpy.callAsFunctionContextRecordDeclinedActivityThrowableError = TestingError.error

    await viewModel.decline()

    #expect(declinePresentationUseCaseSpy.callAsFunctionContextRecordDeclinedActivityCallsCount == 1)

    #expect(viewModel.redirectUri == nil)
    #expect(viewModel.destination == nil)
    #expect(!viewModel.isDeclining)
  }

  @Test
  func decline_secondTap_doesNotDeclineAgain() async {
    declinePresentationUseCaseSpy.callAsFunctionContextRecordDeclinedActivityReturnValue = Self.presentationResponse

    await viewModel.decline()
    await viewModel.decline()

    #expect(declinePresentationUseCaseSpy.callAsFunctionContextRecordDeclinedActivityCallsCount == 1)
  }

  // MARK: Private

  private static let redirectUri = URL(string: "https://verifier.ch")
  private static let presentationResponse = PresentationResponse(redirectUri: redirectUri)
  private static let contextMock = AuthorizationRequestContext.Mock.vcSdJwtSample
  private static let datasetMock = ErrorDataset([.title("Presentation error")])

  private let declinePresentationUseCaseSpy: DeclinePresentationUseCaseProtocolSpy

  private let viewModel: PresentationErrorViewModel
}
