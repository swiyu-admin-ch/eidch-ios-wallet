import Foundation

// MARK: - AppError

/// A support-facing error that can be reported to analytics and displayed to users as a technical error code.
/// An example would be `AB100`.
///
/// Error codes follow the format:
///
///     <FEATURE-ID><CATEGORY>
///
/// Where:
/// - `FEATURE-ID` identifies the feature/module.
/// - `CATEGORY` identifies the error type.
///
/// Error categories:
/// - `0xx`: General / Catch-all
/// - `1xx`: Lifecycle / Setup
/// - `2xx`: Connection / Network
/// - `3xx`: Parsing / Deserialization
/// - `4xx`: Validation / Business Logic
/// - `5xx`: Internal / Unexpected
public protocol AppError: LocalizedError, Equatable, Sendable {
  var code: String { get }
}

extension AppError where Self: RawRepresentable, RawValue == String {
  public var code: String {
    rawValue
  }
}

// MARK: - CommonAppError

public enum CommonAppError: AppError {
  case unknown(underlyingError: Error)

  public var code: String {
    switch self {
    case .unknown: "ZZ000"
    }
  }

  public var failureReason: String? {
    switch self {
    case .unknown(let underlyingError): "Unexpected error: \(underlyingError.localizedDescription)"
    }
  }

  public static func == (lhs: CommonAppError, rhs: CommonAppError) -> Bool {
    switch (lhs, rhs) {
    case (.unknown, .unknown): true
    }
  }
}
