import BITCore
import JWSETKit

extension JSONWebContentEncryptionAlgorithm {

  init(from encryptionAlgorithm: EncryptionAlgorithm) throws {
    switch encryptionAlgorithm {
    case .A256GCM:
      self = .aesEncryptionGCM256
    case .unknown:
      throw JSONWebContentEncryptionAlgorithmError.unknownEncryptionAlgorithm
    }
  }
}

// MARK: - JSONWebContentEncryptionAlgorithmError

enum JSONWebContentEncryptionAlgorithmError: String, AppError {
  case unknownEncryptionAlgorithm = "EA000"

  var failureReason: String? {
    switch self {
    case .unknownEncryptionAlgorithm: "Unknown encryption algorithm used"
    }
  }
}
