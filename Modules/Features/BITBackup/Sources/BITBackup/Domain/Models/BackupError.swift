import BITCore

enum BackupError: AppError {
  case recoveryKeyMismatch
  case missingCredentialData
  case unsupportedKey
  case missingIssuerMetadata
  case backupCreationFailed(Error)
  case metadataUpdateFailed(Error)

  // MARK: Internal

  var code: String {
    switch self {
    case .recoveryKeyMismatch: "BU400"
    case .missingCredentialData: "BU401"
    case .unsupportedKey: "BU403"
    case .missingIssuerMetadata: "BU404"
    case .backupCreationFailed: "BU500"
    case .metadataUpdateFailed: "BU501"
    }
  }

  var failureReason: String? {
    switch self {
    case .recoveryKeyMismatch: "Recovery key confirmation does not match the recovery key"
    case .missingCredentialData: "Credential has no bundle items to back up"
    case .unsupportedKey: "Key cannot be exported for backup"
    case .missingIssuerMetadata: "Credential issuer metadata is missing from the backup data"
    case .backupCreationFailed(let error): "Creating the encrypted backup file failed, reason: \(error.localizedDescription)"
    case .metadataUpdateFailed(let error): "Saving the last backup creation date failed, reason: \(error.localizedDescription)"
    }
  }

  static func == (lhs: BackupError, rhs: BackupError) -> Bool {
    lhs.code == rhs.code
  }
}
