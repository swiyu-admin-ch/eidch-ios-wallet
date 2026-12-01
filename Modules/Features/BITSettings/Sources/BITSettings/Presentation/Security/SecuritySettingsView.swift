import BITAppAuth
import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - SecuritySettingsView

struct SecuritySettingsView: View {

  // MARK: Internal

  var body: some View {
    SettingsPage(title: L10n.settingsGeneralSecurityPrivacyScreenTitle) {
      SettingsSection(title: L10n.settingsGeneralSecurityPrivacySecuritySectionTitle) {
        SettingsItem(
          image: Assets.lock.swiftUIImage,
          title: L10n.settingsGeneralSecurityPrivacySecurityChangePasswordBody,
          type: .navigation { navigator.navigate(to: SettingsDestinations.changePassword(viewModel)) })
        SettingsItem(
          image: viewModel.biometricType.image,
          title: L10n.settingsGeneralSecurityPrivacySecurityUnlockBiometricBody(viewModel.biometricType.text),
          detail: viewModel.biometricItemDetail,
          type: viewModel.biometricItemType,
          hasDivider: false)
      }

      SettingsSection(title: L10n.settingsGeneralSecurityPrivacyDataProtectionSectionTitle) {
        SettingsItem(
          image: Assets.diagnostic.swiftUIImage,
          title: L10n.settingsGeneralSecurityPrivacyDataProtectionShareDataBody,
          detail: L10n.settingsGeneralSecurityPrivacyDataProtectionShareDataNote,
          type: .toggle(isOn: $viewModel.isAnalyticsEnabled, isLoading: $viewModel.isAnalyticsLoading) {
            Task {
              await viewModel.updateAnalyticsStatus()
            }
          })
        SettingsItem(
          icon: .empty,
          title: L10n.settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataBody,
          type: .navigation { navigator.navigate(to: SettingsDestinations.diagnosticData) })
        SettingsItem(
          image: Assets.activityHistory.swiftUIImage,
          title: L10n.settingsGeneralSecurityPrivacyDataProtectionActivityHistoryBody,
          type: .navigation { navigator.navigate(to: SettingsDestinations.activityHistory) })
        SettingsItem(
          image: Assets.privacy.swiftUIImage,
          title: L10n.settingsGeneralSecurityPrivacyDataProtectionPrivacyPolicyLinkText,
          type: .link(L10n.settingsGeneralSecurityPrivacyDataProtectionPrivacyPolicyLinkValue),
          hasDivider: false)
      }
    }
    .onAppear(perform: viewModel.onAppear)
    .toast($viewModel.toast)
    .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @InjectedObservable(\.securitySettingsViewModel) private var viewModel: SecuritySettingsViewModel
}

#Preview {
  SecuritySettingsView()
}
