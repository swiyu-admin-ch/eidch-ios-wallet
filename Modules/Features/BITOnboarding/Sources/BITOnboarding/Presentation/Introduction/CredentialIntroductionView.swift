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
    InformationView {
      InformationHero(image: Assets.eId.swiftUIImage, background: .image(ThemingAssets.Gradient.gradient5.swiftUIImage))
    } content: {
      InformationTitle(L10n.tkOnboardingIntroductionStepNeverForgetPrimary)
      InformationBody(L10n.tkOnboardingIntroductionStepNeverForgetSecondary)
    } actions: {
      InformationButton(L10n.tkGlobalContinue) {
        navigator.navigate(to: OnboardingDestinations.privacyPermission)
      }
    }
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator

}
