import BITAnalytics
import Foundation

// MARK: - AppErrorEvent

public struct AppErrorEvent: AnalyticsErrorEventProtocol, Equatable, Hashable {

  // MARK: Lifecycle

  public init(from appError: any AppError, codePrefix: String = "XY") {
    self.appError = appError
    self.codePrefix = codePrefix
  }

  // MARK: Public

  /// Display code that a user will see in case of an error. An example would be `CPAU100-4264`.
  ///
  /// Display codes follow the format:
  ///
  ///     <CODE-PREFIX><FEATURE-ID><CATEGORY>-<OCCURRENCE-ID>
  ///
  /// Where:
  /// - `CODE-PREFIX` identifies the context in which this error occurred (usually a view model) using two characters (e.g. `CP`)
  /// - `FEATURE-ID` identifies the feature/module using two characters (e.g. `AU`)
  /// - `CATEGORY` identifies the error type using three digits (e.g. `100`)
  /// - `OCCURRENCE-ID` identifies this specific error case using 4 random digits (e.g. `4264`)
  public var displayCode: String {
    "\(codePrefix)\(appError.code)-\(occurrenceId)"
  }

  public static func == (lhs: AppErrorEvent, rhs: AppErrorEvent) -> Bool {
    type(of: lhs.appError) == type(of: rhs.appError) && lhs.appError.code == rhs.appError.code
  }

  public func error() -> any Error {
    appError
  }

  public func name(_ provider: any AnalyticsProviderProtocol.Type) -> String {
    if case .unknown(let underlyingError) = appError as? CommonAppError {
      let error = underlyingError as NSError
      return "\(displayCode) \(error.domain) \(error.code)"
    }

    let caseName = String(describing: appError).prefix { $0 != "(" }
    return "\(displayCode) \(type(of: appError)).\(caseName)"
  }

  public func hash(into hasher: inout Hasher) {
    hasher.combine(ObjectIdentifier(type(of: appError)))
    hasher.combine(appError.code)
  }

  // MARK: Private

  private let appError: any AppError
  private let codePrefix: String
  private let occurrenceId = String(format: "%04d", Int.random(in: 0...9999))

}
