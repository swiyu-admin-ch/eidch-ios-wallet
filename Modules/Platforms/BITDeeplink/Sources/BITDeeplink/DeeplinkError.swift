import BITCore
import Foundation

public enum DeeplinkError: String, AppError {
  case invalidUrl = "DD300"
  case routeNotFound = "DD400"

  public var failureReason: String? {
    switch self {
    case .invalidUrl: "Deeplink URL is invalid"
    case .routeNotFound: "Deeplink URL does not route to a screen"
    }
  }
}
