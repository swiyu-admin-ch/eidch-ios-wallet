import BITCore
import Foundation

enum OTPError: String, AppError {
  case invalidFormat = "OT400"
  case forbiddenEmail = "OT401"
  case invalidClientAttestation = "OT402"
  case otpExpired = "OT403"
  case serviceDeactivated = "OT418"
  case tooManyRequests = "OT500"
  case unknown = "OT501"

  var failureReason: String? {
    switch self {
    case .invalidFormat: "OTP or email has invalid format"
    case .forbiddenEmail: "Email for receiving OTP is forbidden"
    case .invalidClientAttestation: "Could not generate client attestation or OTP service returned invalid"
    case .otpExpired: "OTP is expired"
    case .serviceDeactivated: "OTP service is deactivated"
    case .tooManyRequests: "OTP service received too many requests"
    case .unknown: "OTP service returned an unknown error"
    }
  }
}
