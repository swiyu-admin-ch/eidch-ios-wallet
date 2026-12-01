import BITCore
import Foundation

public enum PinCodeError: String, AppError {
  case tooShort = "AU400"
  case empty = "AU401"
  case mismatch = "AU402"
  case wrongPinCode = "AU403"
  case tooLong = "AU404"

  public var failureReason: String? {
    switch self {
    case .tooShort: "Pin code is too short"
    case .empty: "Pin code is empty"
    case .mismatch: "The two new pin code do not match"
    case .wrongPinCode: "Entered wrong pin code"
    case .tooLong: "Pin code is too long"
    }
  }
}
