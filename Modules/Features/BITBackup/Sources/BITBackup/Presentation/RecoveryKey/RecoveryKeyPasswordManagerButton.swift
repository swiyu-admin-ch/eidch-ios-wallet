import AuthenticationServices
import BITL10n
import BITTheming
import SwiftUI

@available(iOS 26.2, *)
struct RecoveryKeyPasswordManagerButton: View {

  // MARK: Internal

  let viewModel: BackupRecoveryKeyViewModel

  var body: some View {
    AsyncButton {
      await viewModel.saveRecoveryKey { recoveryKey in
        guard
          let domain = Bundle.main.object(forInfoDictionaryKey: "RecoveryKeyDomain") as? String,
          !domain.isEmpty
        else {
          return
        }

        try await credentialDataManager.save(
          password: ASPasswordCredential(user: "swiyu recovery key", password: recoveryKey),
          for: ASAutoFillURLScope(host: domain),
          title: L10n.tkBackupRecoveryKeyTitle)
      }
    } label: {
      Text(L10n.tkBackupRecoveryKeySaveToPasswordManager)
        .frame(maxWidth: .infinity)
    }
    .buttonStyle(.secondary)
    .controlSize(.regular)
  }

  // MARK: Private

  @Environment(\.credentialDataManager) private var credentialDataManager
}
