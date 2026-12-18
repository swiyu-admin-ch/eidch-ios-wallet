import BITCore
import Foundation

enum EIDRequestError: String, AppError {
  case missingCaseId = "EI000"
  case missingAuthenticationToken = "EI001"
  case nfcScanAttemptsExhausted = "EI002"
  case sdkInitializationTimeout = "EI003"

  var failureReason: String? {
    switch self {
    case .missingCaseId: "Case id is missing for e-ID request"
    case .missingAuthenticationToken: "Authentication token is missing for e-ID request"
    case .nfcScanAttemptsExhausted: "NFC scan failed the maximum number of times"
    case .sdkInitializationTimeout: "SDK initialization timed out for e-ID request"
    }
  }
}
