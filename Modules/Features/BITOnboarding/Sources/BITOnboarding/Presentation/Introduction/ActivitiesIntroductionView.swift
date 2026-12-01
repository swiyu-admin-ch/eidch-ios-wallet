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
    InformationView(
      image: Assets.history.swiftUIImage,
      backgroundImage: ThemingAssets.Gradient.gradient6.swiftUIImage,
      content: {
        DefaultInformationContentView(
          primary: L10n.tkOnboardingIntroductionStepActivitiesPrimary,
          secondary: L10n.tkOnboardingIntroductionStepActivitiesSecondary)
      },
      footer: {
        DefaultInformationFooterView(
          primaryButtonLabel: L10n.tkGlobalContinue,
          primaryButtonAction: { navigator.navigate(to: OnboardingDestinations.credentialIntroduction) })
      })
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
}
