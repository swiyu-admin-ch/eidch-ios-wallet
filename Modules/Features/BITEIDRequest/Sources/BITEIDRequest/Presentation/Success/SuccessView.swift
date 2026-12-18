import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - SuccessView

struct SuccessView: View {

  // MARK: Lifecycle

  init(caseId: String) {
    self.caseId = caseId
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.timer.swiftUIImage)
    } content: {
      InformationTitle(L10n.tkEidRequestAgentReviewPrimary)
      InformationBody(L10n.tkEidRequestAgentReviewSecondary)
    } actions: {
      InformationButton(L10n.tkGlobalClose) {
        coordinator.cleanup()
        navigator.dismiss(sending: .startRequestCasePolling(caseId: caseId))
      }
    }
    .navigationBarBackButtonHidden()
    .defaultEidRequestToolbar()
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  private let caseId: String

  @Injected(\.eidRequestFlowCoordinator) private var coordinator
}

#if DEBUG
#Preview {
  SuccessView(caseId: "caseId")
}
#endif
