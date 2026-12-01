import BITCore
import Foundation

// MARK: - ProximitySubmissionError

public enum ProximitySubmissionError: AppError {
  case disconnected
  case failed(underlyingErrorMessage: String? = nil)
  case unexpectedTermination

  // MARK: Public

  public var code: String {
    switch self {
    case .disconnected: "PS000"
    case .failed: "PS001"
    case .unexpectedTermination: "PS002"
    }
  }

  public var failureReason: String? {
    switch self {
    case .disconnected: "Proximity connection got disconnected"
    case .failed(let reason): "Proximity connection failed, reason: \(reason ?? "unknown")"
    case .unexpectedTermination: "Proximity connection terminated unexpectedly"
    }
  }

  public static func == (lhs: ProximitySubmissionError, rhs: ProximitySubmissionError) -> Bool {
    switch (lhs, rhs) {
    case (.disconnected, .disconnected): true
    case (.failed, .failed): true
    case (.unexpectedTermination, .unexpectedTermination): true
    default: false
    }
  }
}
