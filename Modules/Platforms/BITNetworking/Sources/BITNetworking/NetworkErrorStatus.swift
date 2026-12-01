import BITCore
import Foundation
import Moya

// MARK: - NetworkErrorStatus

public enum NetworkErrorStatus: AppError, Hashable {

  // >= 400
  case badRequest
  case unauthorized
  case paymentRequired
  case forbidden
  case notFound
  case notAllowed
  case notAcceptable
  case lengthRequired
  case timeout
  case conflict
  case payloadTooLarge
  case uriTooLong
  case unprocessableEntity
  case unsupportedMediaType
  case gone
  case invalidRequest
  case serviceDeactivated

  // >= 500
  case internalServerError
  case notImplemented
  case badGateway
  case serviceUnavailable
  case gatewayTimeout
  case insufficientStorage
  case networkAuthenticationRequired

  // other
  case hostnameNotFound
  case unknown(message: String?)
  case noConnection

  // custom

  /// 400 when receiving badRequest with "error: invalid_grant" in the body
  case invalidGrant
  case pinning

  // MARK: Lifecycle

  init(response: Response) {
    self.init(httpStatusCode: response.statusCode)
    if self == .badRequest {
      self = NetworkErrorStatus.parseBadRequest(response: response)
    }
  }

  init(httpStatusCode: Int) {
    switch httpStatusCode {
    case 400: self = .badRequest
    case 401: self = .unauthorized
    case 402: self = .paymentRequired
    case 403: self = .forbidden
    case 404: self = .notFound
    case 405: self = .notAllowed
    case 406: self = .notAcceptable
    case 408: self = .timeout
    case 409: self = .conflict
    case 410: self = .gone
    case 411: self = .lengthRequired
    case 413: self = .payloadTooLarge
    case 414: self = .uriTooLong
    case 415: self = .unsupportedMediaType
    case 418: self = .serviceDeactivated
    case 422: self = .unprocessableEntity
    case 500: self = .internalServerError
    case 501: self = .notImplemented
    case 502: self = .badGateway
    case 503: self = .serviceUnavailable
    case 504: self = .gatewayTimeout
    case 507: self = .insufficientStorage
    case 511: self = .networkAuthenticationRequired
    default: self = .unknown(message: nil)
    }
  }

  init(customMessage: String) {
    self = .unknown(message: customMessage)
  }

  // MARK: Public

  public var code: String {
    switch self {
    case .invalidRequest: "NS200"
    case .hostnameNotFound: "NS201"
    case .noConnection: "NS202"
    case .pinning: "NS203"
    case .badRequest: "NS400"
    case .unauthorized: "NS401"
    case .paymentRequired: "NS402"
    case .forbidden: "NS403"
    case .notFound: "NS404"
    case .notAllowed: "NS405"
    case .notAcceptable: "NS406"
    case .timeout: "NS408"
    case .conflict: "NS409"
    case .gone: "NS410"
    case .lengthRequired: "NS411"
    case .payloadTooLarge: "NS413"
    case .uriTooLong: "NS414"
    case .unsupportedMediaType: "NS415"
    case .serviceDeactivated: "NS418"
    case .unprocessableEntity: "NS422"
    case .invalidGrant: "NS426"
    case .internalServerError: "NS500"
    case .notImplemented: "NS501"
    case .badGateway: "NS502"
    case .serviceUnavailable: "NS503"
    case .gatewayTimeout: "NS504"
    case .insufficientStorage: "NS507"
    case .networkAuthenticationRequired: "NS511"
    case .unknown: "NS512"
    }
  }

  public var failureReason: String? {
    switch self {
    case .badRequest: "HTTP error code 'bad request'"
    case .unauthorized: "HTTP error code 'unauthorized'"
    case .paymentRequired: "HTTP error code 'payment required'"
    case .forbidden: "HTTP error code 'forbidden'"
    case .notFound: "HTTP error code 'not found'"
    case .notAllowed: "HTTP error code 'not allowed'"
    case .notAcceptable: "HTTP error code 'not acceptable'"
    case .lengthRequired: "HTTP error code 'length required'"
    case .timeout: "HTTP error code 'timeout'"
    case .conflict: "HTTP error code 'conflict'"
    case .payloadTooLarge: "HTTP error code 'payload too large'"
    case .uriTooLong: "HTTP error code 'uri too long'"
    case .unprocessableEntity: "HTTP error code 'unprocessable entity'"
    case .unsupportedMediaType: "HTTP error code 'unsupported media type'"
    case .gone: "HTTP error code 'gone'"
    case .invalidRequest: "Invalid request"
    case .serviceDeactivated: "HTTP error code 'service deactivated'"
    case .internalServerError: "HTTP error code 'internal server error'"
    case .notImplemented: "HTTP error code 'not implemented'"
    case .badGateway: "HTTP error code 'bad gateway'"
    case .serviceUnavailable: "HTTP error code 'service unavailable'"
    case .gatewayTimeout: "HTTP error code 'gateway timeout'"
    case .insufficientStorage: "HTTP error code 'insufficient storage'"
    case .networkAuthenticationRequired: "HTTP error code 'network authentication required'"
    case .hostnameNotFound: "Hostname not found"
    case .unknown(let error): "Unknown network error, reason: \(error ?? "unknown")"
    case .noConnection: "No internet connection"
    case .invalidGrant: "OAuth grant is invalid"
    case .pinning: "Certificate pinning did fail"
    }
  }
}

extension NetworkErrorStatus {

  private enum NetworkErrorBodyValue: String {
    case invalidGrant = "INVALID_GRANT"
  }

  private static let errorMap: [String: NetworkErrorStatus] = [
    NetworkErrorBodyValue.invalidGrant.rawValue.uppercased(): .invalidGrant,
  ]

  private static func parseBadRequest(response: Response) -> NetworkErrorStatus {
    guard
      let responseData = try? JSONDecoder().decode([String: String].self, from: response.data),
      let errorValue = responseData["error"]?.uppercased(),
      let networkError = errorMap[errorValue]
    else { return self.init(httpStatusCode: response.statusCode) }

    return networkError
  }

}

// MARK: LocalizedError

extension NetworkErrorStatus: LocalizedError {

  public var errorName: String {
    "\(self)"
  }
}
