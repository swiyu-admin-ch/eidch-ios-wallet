import BITL10n
import BITTheming
import SwiftUI

struct DiagnosticDataSettingsView: View {

  // MARK: Internal

  var body: some View {
    SettingsPage(title: L10n.settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataScreenTitle) {
      SettingsSection {
        VStack(alignment: .leading, spacing: .x4) {
          Text(L10n.settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataInfoBody)
            .padding(.vertical, .x3)
          VStack(alignment: .leading, spacing: .x1) {
            bulletPoint(L10n.settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataInfoGeneralErrorBody)
            bulletPoint(L10n.settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataInfoCommunicationErrorBody)
            bulletPoint(L10n.settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataInfoAppCrashBody)
          }
        }
        .padding(.vertical, .x4)
        .padding(.horizontal, .x6)
      }
    }
  }

  func bulletPoint(_ title: String) -> some View {
    HStack(spacing: .x1) {
      Assets.checkmark.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(width: checkmarkSize, height: checkmarkSize)
        .accessibilityHidden(true)
      Text(title)
        .multilineTextAlignment(.leading)
        .font(.custom.body)
        .foregroundColor(ThemingAssets.Label.primary.swiftUIColor)
    }
  }

  // MARK: Private

  @ScaledMetric(relativeTo: .body) private var checkmarkSize: CGFloat = 28
}

#Preview {
  DiagnosticDataSettingsView()
}
