import BITL10n
import BITTheming
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - WelcomeIntroductionView

struct WelcomeIntroductionView: View {

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case content = "welcomeIntroductionContent"
  }

  var body: some View {
    InformationView(
      image: Assets.shieldCross.swiftUIImage,
      content: {
        DefaultInformationContentView(
          primary: L10n.tkOnboardingIntroductionStepSecurityPrimary,
          secondary: L10n.tkOnboardingIntroductionStepSecuritySecondary)
      },
      footer: {
        DefaultInformationFooterView(
          primaryButtonLabel: L10n.tkOnboardingIntroductionStepSecurityButtonPrimary,
          primaryButtonAction: { navigator.navigate(to: OnboardingDestinations.securityIntroduction) })
      })
      .toolbar(.visible, for: .navigationBar)
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
}
