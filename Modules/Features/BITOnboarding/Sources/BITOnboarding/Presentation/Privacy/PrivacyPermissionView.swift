import BITL10n
import BITTheming
import FactoryKit
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - PrivacyPermissionView

struct PrivacyPermissionView: View {

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case content = "privacyPermissionContent"
    case privacyLink
    case acceptButton
    case declineButton
  }

  var body: some View {
    InformationView {
      InformationHero(image: Assets.verifyCross.swiftUIImage, background: .image(ThemingAssets.Gradient.gradient6.swiftUIImage))
    } content: {
      main
    } actions: {
      InformationButton(L10n.tkOnboardingAnalyticsButtonPrimary) {
        Task { await viewModel.updatePrivacyPolicy(to: true) }
      }

      InformationButton(L10n.tkOnboardingAnalyticsButtonSecondary, identifier: InformationButton.secondaryButton) {
        Task { await viewModel.updatePrivacyPolicy(to: false) }
      }
      .buttonStyle(.secondary)
    }
    .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @Environment(\.openURL) private var openURL

  @InjectedObservable(\.privacyPermissionViewModel) private var viewModel: PrivacyPermissionViewModel

}

// MARK: - Components

extension PrivacyPermissionView {

  private var main: some View {
    VStack(alignment: .leading, spacing: .x6) {
      InformationTitle(
        L10n.tkOnboardingAnalyticsPrimary)

      InformationBody(L10n.tkOnboardingAnalyticsSecondary)

      InformationLink(L10n.tkOnboardingAnalyticsTertiaryLinkText) {
        viewModel.openPrivacyPolicy(openURL)
      }
    }
    .frame(maxWidth: .infinity)
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

}

#Preview {
  PrivacyPermissionView()
}
