import BITCore
import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

// MARK: - CompletionErrorView

struct CompletionErrorView: View {

  // MARK: Internal

  let errorEvent: AppErrorEvent

  var body: some View {
    InformationView {
      InformationHero(
        image: Assets.xmarkCircle.swiftUIImage,
        background: .color(ThemingAssets.Background.secondary.swiftUIColor))
    } content: {
      InformationTitle(L10n.tkOnboardingDoneErrorPrimary)
      InformationBody(L10n.tkOnboardingDoneErrorSecondary)
      InformationCaption(errorEvent.displayCode)
    } actions: {
      InformationButton(L10n.tkOnboardingDoneErrorButtonPrimary) {
        navigator.returnToCheckpoint(OnboardingCheckpoints.setup)
      }
    }
    .navigationBarBackButtonHidden()
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
}
