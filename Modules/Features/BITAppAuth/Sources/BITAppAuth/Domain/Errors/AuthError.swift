import BITCore
import Foundation

public enum AuthError: AppError {
  case biometricPolicyEvaluationFailed
  case biometricNotAvailable
  case LAContextError(reason: String)
  case missingUniquePassphrase

  // MARK: Public

  public var code: String {
    switch self {
    case .biometricPolicyEvaluationFailed: "AU000"
    case .biometricNotAvailable: "AU001"
    case .LAContextError: "AU500"
    case .missingUniquePassphrase: "AU501"
    }
  }

  public var failureReason: String? {
    switch self {
    case .biometricPolicyEvaluationFailed: "Biometric policy could not be evaluated"
    case .biometricNotAvailable: "Biometrics are currently unavailable"
    case .LAContextError(reason: let reason): "Couldn't load LAContext, reason: \(reason)"
    case .missingUniquePassphrase: "Unique passphrase is missing"
    }
  }

  public static func == (lhs: AuthError, rhs: AuthError) -> Bool {
    switch (lhs, rhs) {
    case (.biometricPolicyEvaluationFailed, .biometricPolicyEvaluationFailed):
      true
    case (.biometricNotAvailable, .biometricNotAvailable):
      true
    case (.LAContextError(let lhsReason), .LAContextError(let rhsReason)):
      lhsReason == rhsReason
    case (.missingUniquePassphrase, .missingUniquePassphrase):
      true
    default:
      false
    }
  }
}
