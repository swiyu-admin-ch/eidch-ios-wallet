import Foundation

/// Errors thrown while evaluating a `TimeLimitedRegex`.
public enum RegexEvaluationError: String, AppError {
  case timeout = "RE400"

  public var failureReason: String? {
    switch self {
    case .timeout: "Regex could not be evaluated within the timeout"
    }
  }
}
