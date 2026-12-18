import BITCore
import BITL10n
import BITTheming

extension ErrorDataset {
  static func backupCreation(_ errorEvent: AppErrorEvent) -> ErrorDataset {
    ErrorDataset([
      .title(L10n.tkErrorBackupCreationPrimary),
      .body(L10n.tkErrorBackupCreationSecondary),
      .captionErrorCode(errorEvent),
    ], errorEvent: errorEvent)
  }
}
