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
    InformationView(
      image: Assets.xmarkCircle.swiftUIImage,
      backgroundColor: ThemingAssets.Background.secondary.swiftUIColor,
      content: {
        DefaultInformationContentView(
          primary: L10n.tkOnboardingDoneErrorPrimary,
          secondary: L10n.tkOnboardingDoneErrorSecondary,
          tertiary: errorEvent.displayCode)
      },
      footer: {
        DefaultInformationFooterView(
          primaryButtonLabel: L10n.tkOnboardingDoneErrorButtonPrimary,
          primaryButtonAction: {
            navigator.returnToCheckpoint(OnboardingCheckpoints.setup)
          })
      })
      .navigationBarBackButtonHidden()
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
}
