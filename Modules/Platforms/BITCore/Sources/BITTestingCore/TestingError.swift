import BITCore
import Foundation

// MARK: - TestingError

public enum TestingError: String, AppError {
  case error = "TT000"
}

// MARK: CustomStringConvertible

extension TestingError: CustomStringConvertible {
  public var description: String {
    switch self {
    case .error: "error"
    }
  }
}
