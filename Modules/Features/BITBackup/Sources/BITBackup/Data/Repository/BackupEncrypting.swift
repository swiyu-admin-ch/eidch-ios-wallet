import BITSwiyuSharedKMP
import Spyable

// MARK: - BackupEncrypting

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol BackupEncrypting {
  func encrypt(recoveryKey: String) throws -> PlatformFile
}

// MARK: - BITSwiyuSharedKMP.Backup + BackupEncrypting

extension BITSwiyuSharedKMP.Backup: BackupEncrypting { }
