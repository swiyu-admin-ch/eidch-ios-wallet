import BITEIDRequestShared
import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - LegalRepresentantConsentStateView

struct LegalRepresentantConsentStateView: View {

  // MARK: Lifecycle

  init(state: RequestCaseViewState) {
    _viewModel = State(initialValue: Container.shared.legalRepresentantConsentStateViewModel(state))
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: viewModel.image)
    } content: {
      content
    } actions: {
      InformationButton(viewModel.primaryButtonText) {
        viewModel.primaryAction()
      }
    }
    .navigationDismiss(trigger: $viewModel.isNavigationCloseTriggered)
    .navigate(to: $viewModel.destination)
    .defaultEidRequestToolbar()
    .navigationBarBackButtonHidden()
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case tertiaryText
    case startDateText
  }

  @State private var viewModel: LegalRepresentantConsentStateViewModel
}

extension LegalRepresentantConsentStateView {
  @ViewBuilder
  private var content: some View {
    if case .inQueue(let inQueueStateViewModel) = viewModel.state, inQueueStateViewModel.isLegalRepresentantConsentVerified {
      queueInformationViewContent(inQueueStateViewModel)
    } else if case .readyForOnlineSession(let readyForOnlineSessionViewModel) = viewModel.state {
      readyForOnlineSessionContent(readyForOnlineSessionViewModel)
    } else {
      InformationTitle(viewModel.primaryText)
      InformationBody(viewModel.secondaryText)
    }
  }

  @ViewBuilder
  private func queueInformationViewContent(_ inQueueStateViewModel: InQueueStateViewModel) -> some View {
    InformationTitle(viewModel.primaryText)
    InformationBody(viewModel.secondaryText)
    InformationBody(L10n.tkEidRequestQueuingBody2Ios, identifier: AccessibilityIdentifier.tertiaryText.rawValue)
    InformationBody(inQueueStateViewModel.formattedDate, identifier: AccessibilityIdentifier.startDateText.rawValue)
      .emphasized()
  }

  @ViewBuilder
  private func readyForOnlineSessionContent(_ readyForOnlineSessionViewModel: ReadyForOnlineSessionStateViewModel) -> some View {
    InformationTitle(viewModel.primaryText)
    InformationBody(readyForOnlineSessionSecondaryText(readyForOnlineSessionViewModel))
  }

  private func readyForOnlineSessionSecondaryText(_ readyForOnlineSessionViewModel: ReadyForOnlineSessionStateViewModel) -> Text {
    if readyForOnlineSessionViewModel.isLegalRepresentantConsentVerified {
      Text(L10n.tkEidRequestLegalRepresentantGivenConsentReadyForAVSecondary)
    } else {
      Text("\(L10n.tkEidRequestLegalRepresentantPendingConsentReadyForAVSecondaryPrefix) \(Text(readyForOnlineSessionViewModel.formattedDateAndTime).font(.custom.bodyBold)) \(L10n.tkEidRequestLegalRepresentantPendingConsentReadyForAVSecondarySuffix)")
    }
  }
}
