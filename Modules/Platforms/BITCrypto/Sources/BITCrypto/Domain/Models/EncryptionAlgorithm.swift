import BITCore
import Foundation

// MARK: - EncryptionAlgorithm

public enum EncryptionAlgorithm: String, Codable, Sendable {
  case A256GCM
  case unknown

  public init(from decoder: Decoder) throws {
    let value = try decoder.singleValueContainer().decode(String.self)
    self = Self(rawValue: value) ?? .unknown
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.singleValueContainer()
    switch self {
    case .A256GCM:
      try container.encode(rawValue)
    case .unknown:
      throw EncryptionAlgorithmError.unknownEncryptionAlgorithm
    }
  }
}

// MARK: - EncryptionAlgorithmError

enum EncryptionAlgorithmError: String, AppError {
  case unknownEncryptionAlgorithm = "UE000"

  var failureReason: String? {
    switch self {
    case .unknownEncryptionAlgorithm: "Unknown encryption algorithm used"
    }
  }
}
