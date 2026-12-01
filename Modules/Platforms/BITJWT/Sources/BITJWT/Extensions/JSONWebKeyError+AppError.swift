import BITCore
import Foundation
import JWSETKit

extension JSONWebKeyError: @retroactive AppError {
  public var code: String {
    switch self {
    case .unknownAlgorithm: "WK000"
    case .unknownKeyType: "WK001"
    case .decryptionFailed: "WK002"
    case .keyNotFound: "WK003"
    case .operationNotAllowed: "WK004"
    case .invalidKeyFormat: "WK005"
    }
  }

  public var failureReason: String? {
    switch self {
    case .unknownAlgorithm: "Signature/Encryption algorithm not supported for JOSE operations"
    case .unknownKeyType: "Key type is not supported for JOSE operations"
    case .decryptionFailed: "Decrypting cipher-text using given key is not possible for JOSE operation"
    case .keyNotFound: "Failed to find given key for JOSE operation"
    case .operationNotAllowed: "JOSE operation not allowed"
    case .invalidKeyFormat: "Invalid key format for JOSE operation"
    }
  }
}
