import BITAppAuth
import BITBackup
import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - BackupView

struct BackupView: View {

  // MARK: Internal

  var body: some View {
    SettingsPage(title: L10n.tkSettingsBackupTitle) {
      SettingsSection {
        VStack(alignment: .leading, spacing: .x4) {
          HeaderCell(
            image: Assets.backupSymbol.swiftUIImage,
            title: L10n.tkSettingsBackupSwiyuBackupTitle,
            bodyText: L10n.tkSettingsBackupSwiyuBackupBody)

          if let url = URL(string: L10n.tkSettingsBackupSwiyuBackupMoreInformationLinkValue) {
            CustomLink(to: url, label: L10n.tkSettingsBackupSwiyuBackupMoreInformationLinkText)
              .padding(.top, .x2)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.x4)
      }

      SettingsSection(title: L10n.tkSettingsBackupCreateBackupSectionTitle) {
        SettingsItem(
          image: Assets.download.swiftUIImage,
          title: L10n.tkSettingsBackupCreateBackup,
          type: .navigation { authenticate(destination: .recoveryKey) },
          hasDivider: viewModel.lastCreatedAt != nil)
          .disabled(authenticationTask != nil || viewModel.isWalletEmpty)

        if let lastCreatedAt = viewModel.lastCreatedAt {
          SettingsItem(
            image: Assets.key.swiftUIImage,
            title: L10n.tkSettingsBackupShowRecoveryKeyTitle,
            type: .navigation { authenticate(destination: .showRecoveryKey) })
            .disabled(authenticationTask != nil)
          SettingsItem(
            title: L10n.tkSettingsBackupLastBackupTitle,
            detail: lastCreatedAt.formatted(date: .numeric, time: .shortened),
            hasDivider: false)
        }
      } footer: {
        if viewModel.isWalletEmpty {
          Text(L10n.tkSettingsBackupCreateBackupEmptyWallet)
            .font(.custom.footnote)
            .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
            .padding(.horizontal, .x2)
        }
      }

      SettingsSection(title: L10n.tkSettingsBackupRestoreBackupSectionTitle) {
        SettingsItem(
          image: Assets.restore.swiftUIImage,
          title: L10n.tkSettingsBackupImportBackup,
          type: .navigation {
            #warning("TODO: EIDNUCLEUS-89")
          },
          hasDivider: false)
      }
    }
    .navigationCheckpoint(BackupCheckpoints.backup)
    .task { await viewModel.onAppear() }
    .onDisappear {
      if loginViewModel.state == .loginBiometrics {
        cancelAuthentication()
      }
    }
    .closeButtonToolbar { navigator.dismiss() }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @State private var authenticationTask: Task<Void, Never>?

  @InjectedObservable(\.backupViewModel) private var viewModel: BackupViewModel
  @InjectedObservable(\.confirmationLoginViewModel) private var loginViewModel: LoginViewModel

  private func authenticate(destination: BackupDestinations) {
    authenticationTask = Task {
      defer { authenticationTask = nil }

      await loginViewModel.authenticate()

      if loginViewModel.state == .authenticated {
        onAuthenticated(destination: destination)
      } else if loginViewModel.state == .loginPassword {
        navigator.navigate(to: BackupDestinations.passwordConfirmation(
          loginViewModel: loginViewModel,
          message: destination == .showRecoveryKey ? L10n.tkBackupShowRecoveryKeySwiyuPasswordPassphraseBody : L10n.tkBackupSwiyuPasswordPassphraseBody,
          onAuthenticated: { onAuthenticated(destination: destination) },
          onClose: cancelAuthentication))
      }
    }
  }

  private func onAuthenticated(destination: BackupDestinations) {
    cancelAuthentication()

    navigator.navigate(to: destination)
  }

  private func cancelAuthentication() {
    authenticationTask?.cancel()
    loginViewModel.cancel()
  }
}

#Preview {
  BackupView()
}
