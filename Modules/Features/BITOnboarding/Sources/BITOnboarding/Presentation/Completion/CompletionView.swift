import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

struct CompletionView: View {

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(
        image: Assets.checkmarkCircle.swiftUIImage,
        background: .color(ThemingAssets.Background.secondary.swiftUIColor))
    } content: {
      InformationTitle(L10n.tkOnboardingDonePrimary)
      InformationBody(L10n.tkOnboardingDoneSecondary)
    } actions: {
      InformationButton(L10n.tkGlobalContinue) {
        navigator.send(OnboardingEvent.finished)
      }
    }
    .navigationBarBackButtonHidden()
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
}
