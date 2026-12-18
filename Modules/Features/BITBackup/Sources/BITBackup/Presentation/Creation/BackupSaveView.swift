import BITL10n
import BITTheming
import SwiftUI

struct BackupSaveView: View {

  // MARK: Internal

  let backupURL: URL
  let onDone: () -> Void

  var body: some View {
    SettingsPage(title: L10n.tkBackupSaveTitle) {
      SettingsSection {
        VStack(alignment: .leading, spacing: .x4) {
          HeaderCell(
            image: Assets.saveSymbol.swiftUIImage,
            title: L10n.tkBackupSavePrimary,
            bodyText: L10n.tkBackupSaveSecondary)

          if let url = URL(string: L10n.tkBackupSaveMoreInformationLinkValue) {
            CustomLink(to: url, label: L10n.tkBackupSaveMoreInformationLinkText)
              .padding(.top, .x2)
          }
        }
        .padding(.x4)
      }

      SettingsSection(title: L10n.tkBackupSaveFileSectionTitle) {
        HStack(spacing: .x4) {
          Assets.folderIcon.swiftUIImage
            .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
            .accessibilityHidden(true)
          Text(backupURL.lastPathComponent)
            .font(.custom.bodyEmphasized)
            .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
        }
        .padding(.x6)
      }
    }
    .safeAreaInset(edge: .bottom) {
      footerButtons
    }
    .navigationBarBackButtonHidden()
    .interactiveDismissDisabled()
  }

  // MARK: Private

  private var footerButtons: some View {
    ButtonSheet(colorConfig: .secondary) {
      VStack(spacing: .x4) {
        ShareLink(item: backupURL) {
          Text(L10n.tkBackupSaveButtonSave)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.primary)

        Button(action: onDone) {
          Text(L10n.tkBackupSaveButtonDone)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.secondary)
      }
      .controlSize(.large)
      .frame(maxWidth: 635)
    }
  }
}

#Preview {
  NavigationStack {
    BackupSaveView(backupURL: URL(fileURLWithPath: "/backup-2026-10-02.wbak"), onDone: {})
  }
}
