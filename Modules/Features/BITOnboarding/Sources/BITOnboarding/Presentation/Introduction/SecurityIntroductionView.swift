import BITL10n
import BITTheming
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - SecurityIntroductionView

struct SecurityIntroductionView: View {

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case content = "securityIntroductionContent"
  }

  var body: some View {
    InformationView(
      image: Assets.shieldPerson.swiftUIImage,
      backgroundImage: ThemingAssets.Gradient.gradient7.swiftUIImage,
      content: {
        DefaultInformationContentView(
          primary: L10n.tkOnboardingIntroductionStepYourDataPrimary,
          secondary: L10n.tkOnboardingIntroductionStepYourDataSecondary,
          tertiary: L10n.tkOnboardingIntroductionStepYourDataTertiaryLinkText,
          tertiaryAction: openDataProtectionLink)
      },
      footer: {
        DefaultInformationFooterView(
          primaryButtonLabel: L10n.tkGlobalContinue,
          primaryButtonAction: { navigator.navigate(to: OnboardingDestinations.activitiesIntroduction) })
      })
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

  // MARK: Private

  @Environment(\.openURL) private var openURL
  @Environment(\.navigator) private var navigator: Navigator

  private func openDataProtectionLink() {
    guard let url = URL(string: L10n.tkOnboardingIntroductionStepYourDataTertiaryLinkValue) else { return }
    openURL(url)
  }

}
