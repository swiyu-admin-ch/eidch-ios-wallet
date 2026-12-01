import BITCore
import Foundation

public enum VaultError: AppError {

  case keyGenerationError(reason: String)
  case keyRetrievalError(reason: String)
  case keyDeletionError(reason: String)
  case publicKeyRetrievalError
  case encryptionError(String)
  case decryptionError(String)
  case algorithmNotSupported
  case keyToDataFailed(reason: String)
  case secretSavingError(reason: String)
  case secretDeletingError(reason: String)
  case secretRetrievalError(reason: String)

  // MARK: Public

  public var code: String {
    switch self {
    case .keyGenerationError: "VA000"
    case .keyRetrievalError: "VA001"
    case .keyDeletionError: "VA002"
    case .publicKeyRetrievalError: "VA003"
    case .encryptionError: "VA004"
    case .decryptionError: "VA005"
    case .keyToDataFailed: "VA006"
    case .secretSavingError: "VA007"
    case .secretDeletingError: "VA008"
    case .secretRetrievalError: "VA009"
    case .algorithmNotSupported: "VA400"
    }
  }

  public var failureReason: String? {
    switch self {
    case .keyGenerationError(let reason): "Key could not be generated in vault, reason: \(reason)"
    case .keyRetrievalError(let reason): "Key could not be retrieved from vault, reason: \(reason)"
    case .keyDeletionError(let reason): "Key could not be deleted from vault, reason: \(reason)"
    case .publicKeyRetrievalError: "Public key could not be derived from private key"
    case .encryptionError(let reason): "Could not encrypt data, reason: \(reason)"
    case .decryptionError(let reason): "Could not decrypt data, reason: \(reason)"
    case .keyToDataFailed(let reason): "Key could not be converted to data, reason: \(reason)"
    case .secretSavingError(let reason): "Secret data could not be saved, reason: \(reason)"
    case .secretDeletingError(let reason): "Secret data could not be deleted, reason: \(reason)"
    case .secretRetrievalError(let reason): "Secret data could not be retrieved, reason: \(reason)"
    case .algorithmNotSupported: "Algorithm is not supported by hardware"
    }
  }}
