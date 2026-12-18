import BITCore
import Foundation

enum ActivityRenderingError: String, AppError {
  case batchNotFound = "AY000"
  case batchItemNotFound = "AY001"

  var failureReason: String? {
    switch self {
    case .batchNotFound: "Batch of the activity was not found locally"
    case .batchItemNotFound: "Batch item of the activity was not found locally"
    }
  }
}
