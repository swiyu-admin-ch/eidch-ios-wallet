import BITAppAuth
import BITL10n
import NavigatorUI
import SwiftUI

// MARK: - BackupDestinations

public enum BackupDestinations: Hashable {
  case passwordConfirmation(loginViewModel: LoginViewModel, message: String, onAuthenticated: @MainActor () -> Void, onClose: @MainActor () -> Void)
  case recoveryKey
  case showRecoveryKey
  case recoveryKeyConfirmation
  case creation(recoveryKey: String)

  // MARK: Public

  public nonisolated static func == (lhs: BackupDestinations, rhs: BackupDestinations) -> Bool {
    switch (lhs, rhs) {
    case (.passwordConfirmation(let lhsViewModel, let lhsMessage, _, _), .passwordConfirmation(let rhsViewModel, let rhsMessage, _, _)):
      lhsViewModel === rhsViewModel && lhsMessage == rhsMessage
    case (.creation(let lhsKey), .creation(let rhsKey)):
      lhsKey == rhsKey
    case (.recoveryKey, .recoveryKey),
         (.recoveryKeyConfirmation, .recoveryKeyConfirmation),
         (.showRecoveryKey, .showRecoveryKey):
      true
    default:
      false
    }
  }

  public nonisolated func hash(into hasher: inout Hasher) {
    switch self {
    case .passwordConfirmation(let viewModel, let message, _, _):
      hasher.combine("passwordConfirmation")
      hasher.combine(ObjectIdentifier(viewModel))
      hasher.combine(message)
    case .recoveryKey:
      hasher.combine("recoveryKey")
    case .showRecoveryKey:
      hasher.combine("showRecoveryKey")
    case .recoveryKeyConfirmation:
      hasher.combine("recoveryKeyConfirmation")
    case .creation(let recoveryKey):
      hasher.combine("creation")
      hasher.combine(recoveryKey)
    }
  }
}

// MARK: NavigationDestination

extension BackupDestinations: NavigationDestination {
  public var method: NavigationMethod {
    .push
  }

  public var body: some View {
    switch self {
    case .passwordConfirmation(let viewModel, let message, let onAuthenticated, let onClose):
      PasswordConfirmationView(
        viewModel: viewModel,
        title: L10n.tkBackupSwiyuPasswordPassphraseTitle,
        message: message,
        onAuthenticated: onAuthenticated,
        onClose: onClose)
    case .recoveryKey:
      BackupRecoveryKeyView()
    case .showRecoveryKey:
      BackupRecoveryKeyView(mode: .viewOnly)
    case .recoveryKeyConfirmation:
      BackupRecoveryKeyConfirmationView()
    case .creation(let recoveryKey):
      BackupCreationView(recoveryKey: recoveryKey)
    }
  }
}
