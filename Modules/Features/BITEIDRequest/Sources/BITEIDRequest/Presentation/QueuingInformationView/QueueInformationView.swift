import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - QueueInformationView

struct QueueInformationView: View {

  // MARK: Lifecycle

  init(onlineSessionStartDate: Date) {
    viewModel = Container.shared.queueInformationViewModel(onlineSessionStartDate)
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.timer.swiftUIImage)
    } content: {
      InformationTitle(L10n.eidRequestQueuingTitle)
      InformationBody(L10n.eidRequestQueuingBody)
      InformationBody(L10n.tkEidRequestQueuingBody2Ios, identifier: AccessibilityIdentifier.tertiaryText.rawValue)
      InformationBody(viewModel.expectedOnlineSessionStart, identifier: AccessibilityIdentifier.startDateText.rawValue)
        .emphasized()
    } actions: {
      InformationButton(L10n.tkGlobalContinue) {
        navigator.dismiss()
      }
    }
    .toolbar(.visible)
    .navigationBarBackButtonHidden()
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case tertiaryText
    case startDateText
  }

  @Environment(\.navigator) private var navigator

  private var viewModel: QueueInformationViewModel
}

#Preview {
  QueueInformationView(onlineSessionStartDate: Date())
}
