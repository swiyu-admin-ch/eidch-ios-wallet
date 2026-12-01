import BITL10n
import FactoryKit
import FactoryTesting
import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared

@Suite(.container) @MainActor
struct LegalRepresentantConsentStateViewModelTests {

  // MARK: Lifecycle

  init() {
    Container.shared.eidRequestFlowCoordinator.register { EIDRequestFlowCoordinatorProtocolSpy() }
  }

  // MARK: Internal

  @Test
  func init_inQueueState_legalRepresentantVerified() throws {
    let viewModel = try makeViewModel(for: .Mock.sampleInQueue)

    #expect(viewModel.primaryText == L10n.tkEidRequestConsentOkAvQueuePrimary)
    #expect(viewModel.secondaryText == L10n.tkEidRequestConsentOkAvQueueSecondary)
    #expect(viewModel.primaryButtonText == L10n.tkGlobalClose)
  }

  @Test
  func init_inQueueState_legalRepresentantNotVerified() throws {
    let viewModel = try makeViewModel(for: .Mock.sampleInQueueNotVerified)

    #expect(viewModel.primaryText == L10n.tkEidRequestLegalRepresentantPendingConsentInQueuePrimary)
    #expect(viewModel.secondaryText == L10n.tkEidRequestLegalRepresentantPendingConsentInQueueSecondary)
    #expect(viewModel.primaryButtonText == L10n.tkGlobalClose)
  }

  @Test
  func init_readyForAVState_legalRepresentantVerified() throws {
    let viewModel = try makeViewModel(for: .Mock.sampleAVReady)

    #expect(viewModel.primaryText == L10n.tkEidRequestLegalRepresentantGivenConsentReadyForAVPrimary)
    #expect(viewModel.primaryButtonText == L10n.tkEidRequestLegalRepresentantPendingConsentStartButton)
  }

  @Test
  func init_readyForAVState_legalRepresentantNotVerified() throws {
    let viewModel = try makeViewModel(for: .Mock.sampleAVReadyNotVerified)

    #expect(viewModel.primaryButtonText == L10n.tkGlobalClose)
    #expect(viewModel.primaryText == L10n.tkEidRequestLegalRepresentantPendingConsentReadyForAVPrimary)
  }

  @Test
  func init_expired() throws {
    let viewModel = try makeViewModel(for: .Mock.sampleExpired)

    #expect(viewModel.primaryText == L10n.tkEidRequestLegalRepresentantPendingConsentExpiredPrimary)
    #expect(viewModel.secondaryText == L10n.tkEidRequestLegalRepresentantPendingConsentExpiredSecondary)
    #expect(viewModel.primaryButtonText == L10n.tkGlobalClose)
  }

  @Test
  func primaryAction_readyForOnlineSessionStateVerified_routeToIDCheck() throws {
    let requestCase = EIDRequestCase.Mock.sampleAVReady
    let viewModel = try makeViewModel(for: requestCase)

    viewModel.primaryAction()

    guard case .avIdentityCheck(let caseId) = viewModel.destination else {
      Issue.record("Expected avIdentityCheck destination, got \(String(describing: viewModel.destination))")
      return
    }
    #expect(caseId == requestCase.id)
  }

  // MARK: Private

  private func makeViewModel(for requestCase: EIDRequestCase) throws -> LegalRepresentantConsentStateViewModel {
    try LegalRepresentantConsentStateViewModel(state: RequestCaseViewState(requestCase))
  }
}
