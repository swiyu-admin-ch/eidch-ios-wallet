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
    InformationView {
      InformationHero(image: Assets.shieldCross.swiftUIImage, background: .image(ThemingAssets.Gradient.gradient4.swiftUIImage))
    } content: {
      InformationTitle(L10n.tkOnboardingIntroductionStepSecurityPrimary)
      InformationBody(L10n.tkOnboardingIntroductionStepSecuritySecondary)
    } actions: {
      InformationButton(L10n.tkOnboardingIntroductionStepSecurityButtonPrimary) {
        navigator.navigate(to: OnboardingDestinations.securityIntroduction)
      }
    }
    .toolbar(.visible, for: .navigationBar)
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
}
