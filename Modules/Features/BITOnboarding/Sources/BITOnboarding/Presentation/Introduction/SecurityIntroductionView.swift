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
    InformationView {
      InformationHero(image: Assets.shieldPerson.swiftUIImage, background: .image(ThemingAssets.Gradient.gradient7.swiftUIImage))
    } content: {
      InformationTitle(L10n.tkOnboardingIntroductionStepYourDataPrimary)
      InformationBody(L10n.tkOnboardingIntroductionStepYourDataSecondary)
      InformationLink(L10n.tkOnboardingIntroductionStepYourDataTertiaryLinkText, action: openDataProtectionLink)
    } actions: {
      InformationButton(L10n.tkGlobalContinue) {
        navigator.navigate(to: OnboardingDestinations.activitiesIntroduction)
      }
    }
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
