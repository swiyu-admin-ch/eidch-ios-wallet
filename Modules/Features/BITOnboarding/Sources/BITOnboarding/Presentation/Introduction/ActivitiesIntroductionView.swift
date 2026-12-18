import BITL10n
import BITTheming
import FactoryKit
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - ActivitiesIntroductionView

struct ActivitiesIntroductionView: View {

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case content = "activitiesIntroductionContent"
  }

  var body: some View {
    InformationView {
      InformationHero(image: Assets.history.swiftUIImage, background: .image(ThemingAssets.Gradient.gradient6.swiftUIImage))
    } content: {
      InformationTitle(L10n.tkOnboardingIntroductionStepActivitiesPrimary)
      InformationBody(L10n.tkOnboardingIntroductionStepActivitiesSecondary)
    } actions: {
      InformationButton(L10n.tkGlobalContinue) {
        navigator.navigate(to: OnboardingDestinations.credentialIntroduction)
      }
    }
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
}
