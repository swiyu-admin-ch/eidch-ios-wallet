import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

struct CompletionView: View {

  // MARK: Internal

  var body: some View {
    InformationView(
      image: Assets.checkmarkCircle.swiftUIImage,
      backgroundColor: ThemingAssets.Background.secondary.swiftUIColor,
      content: {
        DefaultInformationContentView(
          primary: L10n.tkOnboardingDonePrimary,
          secondary: L10n.tkOnboardingDoneSecondary)
      },
      footer: {
        DefaultInformationFooterView(
          primaryButtonLabel: L10n.tkGlobalContinue,
          primaryButtonAction: {
            navigator.send(OnboardingEvent.finished)
          })
      })
      .navigationBarBackButtonHidden()
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
}
