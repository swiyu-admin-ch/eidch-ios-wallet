import BITL10n
import BITTheming
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - CredentialIntroductionView

struct CredentialIntroductionView: View {

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case content = "credentialIntroductionContent"
  }

  var body: some View {
    InformationView(
      image: Assets.eId.swiftUIImage,
      backgroundImage: ThemingAssets.Gradient.gradient5.swiftUIImage,
      content: {
        DefaultInformationContentView(
          primary: L10n.tkOnboardingIntroductionStepNeverForgetPrimary,
          secondary: L10n.tkOnboardingIntroductionStepNeverForgetSecondary)
      },
      footer: {
        DefaultInformationFooterView(
          primaryButtonLabel: L10n.tkGlobalContinue,
          primaryButtonAction: { navigator.navigate(to: OnboardingDestinations.privacyPermission) })
      })
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator

}
