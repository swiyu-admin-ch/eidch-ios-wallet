import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - BackupRecoveryKeyView

struct BackupRecoveryKeyView: View {

  // MARK: Lifecycle

  init(mode: BackupRecoveryKeyViewModel.Mode = .createBackup) {
    _viewModel = State(initialValue: Container.shared.backupRecoveryKeyViewModel(mode))
  }

  // MARK: Internal

  var body: some View {
    Content(
      state: viewModel.state,
      mode: viewModel.mode,
      canRotateRecoveryKey: viewModel.canRotateRecoveryKey,
      toast: $viewModel.toast,
      copyRecoveryKey: viewModel.copyRecoveryKey,
      confirmRecoveryKey: viewModel.confirmRecoveryKey,
      rotateRecoveryKey: viewModel.rotateRecoveryKey)
    {
      if #available(iOS 26.2, *) {
        RecoveryKeyPasswordManagerButton(viewModel: viewModel)
      }
    }
    .closeButtonToolbar { navigator.dismiss() }
    .task { await viewModel.onAppear() }
    .navigate(to: $viewModel.destination)
    .navigationReturnToCheckpoint(trigger: $viewModel.shouldReturnToBackup, checkpoint: BackupCheckpoints.backup)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @State private var viewModel: BackupRecoveryKeyViewModel
}

// MARK: BackupRecoveryKeyView.Content

extension BackupRecoveryKeyView {
  fileprivate struct Content<PasswordManagerButton: View>: View {

    // MARK: Lifecycle

    init(
      state: BackupRecoveryKeyViewModel.State,
      mode: BackupRecoveryKeyViewModel.Mode,
      canRotateRecoveryKey: Bool,
      toast: Binding<Toast?>,
      copyRecoveryKey: @escaping () -> Void = {},
      confirmRecoveryKey: @escaping () -> Void = {},
      rotateRecoveryKey: @escaping () async -> Void = {},
      @ViewBuilder passwordManagerButton: () -> PasswordManagerButton)
    {
      self.state = state
      self.mode = mode
      self.canRotateRecoveryKey = canRotateRecoveryKey
      self.toast = toast
      self.copyRecoveryKey = copyRecoveryKey
      self.confirmRecoveryKey = confirmRecoveryKey
      self.rotateRecoveryKey = rotateRecoveryKey
      self.passwordManagerButton = passwordManagerButton()
    }

    // MARK: Internal

    var body: some View {
      SettingsPage(title: L10n.tkBackupRecoveryKeyTitle) {
        SettingsSection {
          VStack(alignment: .leading, spacing: .x4) {
            HeaderCell(
              image: Assets.keySymbol.swiftUIImage,
              title: L10n.tkBackupRecoveryKeyPrimary,
              bodyText: L10n.tkBackupRecoveryKeySecondary)

            if let url = URL(string: L10n.tkBackupRecoveryKeyMoreInformationLinkValue) {
              CustomLink(to: url, label: L10n.tkBackupRecoveryKeyMoreInformationLinkText)
                .padding(.top, .x2)
            }
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.x4)
        }

        SettingsSection {
          switch state {
          case .loading:
            ProgressView()
              .frame(maxWidth: .infinity)
              .padding(.x4)
          case .result(let recoveryKey, _):
            VStack(spacing: .x4) {
              ProtectedView {
                Text(verbatim: recoveryKey.map(String.init).joined(separator: "\u{200B}"))
                  .font(.title3)
                  .multilineTextAlignment(.center)
                  .padding(.x4)
              }

              passwordManagerButton

              Button(action: copyRecoveryKey) {
                Text(L10n.tkBackupRecoveryKeyCopy)
                  .frame(maxWidth: .infinity)
              }
              .buttonStyle(.secondary)
            }
            .padding(.x4)
          }
        } footer: {
          if canRotateRecoveryKey {
            Text(L10n.tkBackupRecoveryKeyFooter)
              .font(.custom.footnote)
              .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
              .padding(.x2)
          }
        }
      }
      .safeAreaInset(edge: .bottom) {
        footerButtons
      }
      .toast(toast)
    }

    // MARK: Private

    private let state: BackupRecoveryKeyViewModel.State
    private let mode: BackupRecoveryKeyViewModel.Mode
    private let canRotateRecoveryKey: Bool
    private let toast: Binding<Toast?>
    private let copyRecoveryKey: () -> Void
    private let confirmRecoveryKey: () -> Void
    private let rotateRecoveryKey: () async -> Void
    private let passwordManagerButton: PasswordManagerButton

    private var footerButtons: some View {
      ButtonSheet(colorConfig: .secondary) {
        Group {
          if canRotateRecoveryKey {
            AdaptiveButtonStack {
              confirmButton
            } secondary: {
              rotationButton
            }
          } else {
            confirmButton
          }
        }
        .controlSize(.large)
        .frame(maxWidth: 635)
      }
    }

    private var confirmButton: some View {
      Button(action: confirmRecoveryKey) {
        Text(mode == .viewOnly ? L10n.tkGlobalFinish : L10n.tkBackupRecoveryKeyConfirm)
          .multilineTextAlignment(.center)
          .frame(maxWidth: .infinity)
      }
      .buttonStyle(.primary)
    }

    private var rotationButton: some View {
      AsyncButton(action: rotateRecoveryKey) {
        Text(L10n.tkBackupRecoveryKeyRenewKey)
          .multilineTextAlignment(.center)
          .frame(maxWidth: .infinity)
      }
      .buttonStyle(.secondary)
    }
  }
}

#Preview {
  BackupRecoveryKeyView.Content(
    state: .result("0123456789AB4CDE8F0123456789ABCD", hasBackup: true),
    mode: .createBackup,
    canRotateRecoveryKey: true,
    toast: .constant(nil))
  {
    EmptyView()
  }
}
