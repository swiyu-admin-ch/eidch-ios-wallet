import BITCore
import Foundation
import Spyable

// MARK: - AuthorizationRequestUrlParserProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol AuthorizationRequestUrlParserProtocol: Sendable {
  func parse(_ url: URL) throws -> AuthorizationRequestUrl
}

// MARK: - AuthorizationRequestUrlParser

struct AuthorizationRequestUrlParser: AuthorizationRequestUrlParserProtocol {

  // MARK: Internal

  func parse(_ url: URL) throws -> AuthorizationRequestUrl {
    if url.scheme == URLScheme.https.rawValue {
      return .https(url)
    }
    guard let parameters = url.queryParameters else { throw AuthorizationRequestUrlParserError.invalidRequestUrl }
    let requestURL = try parseRequestURL(from: parameters)
    let clientId = try parseClientId(from: parameters)
    return .openID4VP(url: requestURL, clientId: clientId)
  }

  // MARK: Private

  private func parseRequestURL(from parameters: [String: String]) throws -> URL {
    guard
      let requestUriString = parameters["request_uri"]?.removingPercentEncoding,
      let requestUri = URL(string: requestUriString)
    else { throw AuthorizationRequestUrlParserError.invalidRequestUrl }
    return requestUri
  }

  private func parseClientId(from parameters: [String: String]) throws -> String {
    guard let clientId = parameters["client_id"]?.removingPercentEncoding else {
      throw AuthorizationRequestUrlParserError.invalidRequestUrl
    }
    return clientId
  }
}

// MARK: - AuthorizationRequestUrlParserError

enum AuthorizationRequestUrlParserError: String, AppError {
  case invalidRequestUrl = "UP300"

  var failureReason: String? {
    switch self {
    case .invalidRequestUrl: "Presentation authorization request URL is invalid"
    }
  }
}
