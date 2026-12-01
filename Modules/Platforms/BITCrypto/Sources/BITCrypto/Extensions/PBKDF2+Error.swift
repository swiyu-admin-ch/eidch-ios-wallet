import BITCore
import CryptoSwift

extension PKCS5.PBKDF2.Error: @retroactive AppError {
  public var code: String {
    switch self {
    case .invalidInput: "CR400"
    case .derivedKeyTooLong: "CR401"
    }
  }

  public var failureReason: String? {
    switch self {
    case .invalidInput: "Invalid input for PBKDF2 key derivation"
    case .derivedKeyTooLong: "Derived PBKDF2 key is too long"
    }
  }
}
