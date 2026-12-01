import FactoryKit
import FactoryTesting
import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared
@testable import BITPresentation
@testable import BITTestingCore

@Suite(.container) @MainActor
struct LegalRepresentantVerificationViewModelTests {

  // MARK: Lifecycle

  init() {
    let getLegalRepresentantAuthorizationRequestContextUseCaseSpy = GetLegalRepresentantAuthorizationRequestContextUseCaseProtocolSpy()
    let updateEIDRequestCaseStatusUseCaseSpy = UpdateEIDRequestCaseStatusUseCaseProtocolSpy()
    self.getLegalRepresentantAuthorizationRequestContextUseCaseSpy = getLegalRepresentantAuthorizationRequestContextUseCaseSpy
    self.updateEIDRequestCaseStatusUseCaseSpy = updateEIDRequestCaseStatusUseCaseSpy

    Container.shared.getLegalRepresentantAuthorizationRequestContextUseCase.register { getLegalRepresentantAuthorizationRequestContextUseCaseSpy }
    Container.shared.updateEIDRequestCaseStatusUseCase.register { updateEIDRequestCaseStatusUseCaseSpy }
    Container.shared.eidRequestFlowCoordinator.register { EIDRequestFlowCoordinatorProtocolSpy() }

    viewModel = LegalRepresentantVerificationViewModel(caseId: mockCaseId)
  }

  // MARK: Internal

  @Test
  func startVerification_success_validRouteCalled() async {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSample
    getLegalRepresentantAuthorizationRequestContextUseCaseSpy.executeForReturnValue = context

    await viewModel.startVerification()

    guard case .external(.presentation(let destinationContext)) = viewModel.destination else {
      Issue.record("Expected destination: .external(.presentation)")
      return
    }

    #expect(destinationContext.authorizationRequest == context.authorizationRequest)
  }

  @Test
  func startVerification_notRequiredError_consentStateRouteCalled() async {
    getLegalRepresentantAuthorizationRequestContextUseCaseSpy.executeForThrowableError = SIDRepositoryError.legalRepresentantNotRequired
    updateEIDRequestCaseStatusUseCaseSpy.executeForReturnValue = EIDRequestCase.Mock.sampleInQueue

    await viewModel.startVerification()

    guard case .legalRepresentantConsentState = viewModel.destination else {
      Issue.record("Expected destination: .legalRepresentantConsentState")
      return
    }

    #expect(true)
  }

  @Test
  func startVerification_useCaseError_errorRouteCalled() async {
    getLegalRepresentantAuthorizationRequestContextUseCaseSpy.executeForThrowableError = TestingError.error

    await viewModel.startVerification()

    guard case .error = viewModel.destination else {
      Issue.record("Expected destination: .error")
      return
    }

    #expect(true)
  }

  // MARK: Private

  private let mockCaseId = "caseId"
  private let viewModel: LegalRepresentantVerificationViewModel
  private let getLegalRepresentantAuthorizationRequestContextUseCaseSpy: GetLegalRepresentantAuthorizationRequestContextUseCaseProtocolSpy
  private let updateEIDRequestCaseStatusUseCaseSpy: UpdateEIDRequestCaseStatusUseCaseProtocolSpy
}
