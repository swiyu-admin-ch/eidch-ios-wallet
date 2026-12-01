import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

#warning("TODO: Implemented in EIDNUCLEUS-29")
struct BackupCreationView: View {

  // MARK: Internal

  var body: some View {
    ProgressView()
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .navigationTitle(L10n.tkSettingsBackupCreateBackup)
      .navigationBarTitleDisplayMode(.inline)
      .navigationBarBackButtonHidden()
      .toolbar {
        CloseButtonToolbar { navigator.dismiss() }
      }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
}

#Preview {
  BackupCreationView()
}
