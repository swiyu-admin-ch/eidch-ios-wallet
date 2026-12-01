import BITCore

enum BackupError: String, AppError {
  case recoveryKeyMismatch = "BU400"
}
