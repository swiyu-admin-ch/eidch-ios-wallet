import BITCore
import Foundation

// MARK: - AuthorizationRequestError

public enum AuthorizationRequestError: AppError {
  case invalidRequestUrl
  case expired
  case notFound
  case invalid(responseURL: URL?, state: String?, responseError: AuthorizationResponseErrorBody.Code)
  case transactionDataNotSupported(responseURL: URL?, state: String?, responseError: AuthorizationResponseErrorBody.Code)
  case unknownRegistry(responseURL: URL?, state: String?, responseError: AuthorizationResponseErrorBody.Code)
  case noInternetConnection

  // MARK: Public

  public var code: String {
    switch self {
    case .invalid: "PR000"
    case .transactionDataNotSupported: "PR001"
    case .noInternetConnection: "PR200"
    case .invalidRequestUrl: "PR400"
    case .expired: "PR401"
    case .notFound: "PR402"
    case .unknownRegistry: "PR403"
    }
  }

  public var failureReason: String? {
    switch self {
    case .invalidRequestUrl: "Presentation authorization request url is invalid"
    case .expired: "Presentation authorization request is expired"
    case .notFound: "Presentation authorization request was not found by verifier"
    case .invalid: "Presentation authorization request is invalid"
    case .transactionDataNotSupported: "Transaction data in presentation authorization request is not supported for the moment"
    case .unknownRegistry: "Actor DID registered in an unknown registry"
    case .noInternetConnection: "No internet connection when fetching presentation authorization request"
    }
  }

  public static func == (lhs: AuthorizationRequestError, rhs: AuthorizationRequestError) -> Bool {
    switch (lhs, rhs) {
    case (.invalidRequestUrl, .invalidRequestUrl): true
    case (.expired, .expired): true
    case (.notFound, .notFound): true
    case (.invalid, .invalid): true
    case (.transactionDataNotSupported, .transactionDataNotSupported): true
    case (.unknownRegistry, .unknownRegistry): true
    case (.noInternetConnection, .noInternetConnection): true
    default: false
    }
  }
}

extension AuthorizationRequestError {

  public init(validationError error: Error, responseURL: URL?, state: String?) {
    switch error {
    case AuthorizationRequestValidationError.transactionDataNotSupported:
      self = .transactionDataNotSupported(responseURL: responseURL, state: state, responseError: .invalidRequest)
    case AuthorizationRequestValidationError.unknownRegistry:
      self = .unknownRegistry(responseURL: responseURL, state: state, responseError: .invalidRequest)
    default:
      self = .invalid(responseURL: responseURL, state: state, responseError: .invalidRequest)
    }
  }
}
