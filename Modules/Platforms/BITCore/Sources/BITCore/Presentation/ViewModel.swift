import BITAnalytics
import FactoryKit
import Foundation

// MARK: - ViewModel

@MainActor
open class ViewModel {

  // MARK: Lifecycle

  public init() {}

  // MARK: Open

  open var errorPrefix: String {
    var className = String(describing: type(of: self))
    className = className.replacing(String(describing: ViewModel.self), with: "")
    return className.filter(\.isUppercase)
  }

  // MARK: Public

  @discardableResult
  public func log(_ error: Error) -> AppErrorEvent {
    let appError = (error as? any AppError) ?? CommonAppError.unknown(underlyingError: error)
    let event = AppErrorEvent(from: appError, codePrefix: errorPrefix)
    analytics.log(errorEvent: event)
    return event
  }

  // MARK: Private

  @Injected(\.analytics) private var analytics
}
