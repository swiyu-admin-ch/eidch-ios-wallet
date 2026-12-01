import BITCore
import BITJWT
import FactoryKit
import Foundation
import Spyable

// MARK: - AuthorizationRequestServiceProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AuthorizationRequestServiceProtocol: Sendable {
  func fetch(from url: URL) async throws -> AuthorizationRequestJWS
  func decline(url: URL, state: String?, with error: AuthorizationResponseErrorBody.Code) async throws -> PresentationResponse?
}

// MARK: - AuthorizationRequestService

struct AuthorizationRequestService: AuthorizationRequestServiceProtocol {

  // MARK: Internal

  func fetch(from url: URL) async throws -> AuthorizationRequestJWS {
    do {
      let requestURL = try urlParser.parse(url)
      let jws = try await repository.fetch(from: requestURL.url)

      try await validate(jws, for: requestURL)

      return jws
    } catch {
      throw mapError(error)
    }
  }

  func decline(url: URL, state: String?, with error: AuthorizationResponseErrorBody.Code) async throws -> PresentationResponse? {
    try await repository.decline(url: url, state: state, with: error)
  }

  // MARK: Private

  @Injected(\.authorizationRequestUrlParser) private var urlParser
  @Injected(\.openID4VPRepository) private var repository
  @Injected(\.authorizationRequestValidator) private var authorizationRequestValidator

  private func validate(_ jws: AuthorizationRequestJWS, for url: AuthorizationRequestUrl) async throws {
    do {
      try validate(jws.payload, for: url)
      try await authorizationRequestValidator.validate(jws, transport: .network)
    } catch {
      throw mapValidationError(error, for: jws.payload)
    }
  }

  private func validate(_ authorizationRequest: AuthorizationRequest, for url: AuthorizationRequestUrl) throws {
    if case .openID4VP(_, let clientId) = url {
      let urlIdentifier = try ClientIdentifier(rawClientId: clientId)
      guard urlIdentifier == authorizationRequest.clientIdentifier else {
        throw AuthorizationRequestServiceError.invalidClientId
      }
    }
  }

  private func mapError(_ error: Error) -> AuthorizationRequestError {
    switch error {
    case let error as AuthorizationRequestError:
      error
    case AuthorizationRequestUrlParserError.invalidRequestUrl:
      .invalidRequestUrl
    case let error as OpenID4VPRepositoryError:
      mapRepositoryError(error) ?? .invalid(responseURL: nil, state: nil, responseError: .invalidRequest)
    default:
      .invalid(responseURL: nil, state: nil, responseError: .invalidRequest)
    }
  }

  private func mapRepositoryError(_ error: OpenID4VPRepositoryError) -> AuthorizationRequestError? {
    switch error {
    case .authorizationRequestExpired: .expired
    case .authorizationRequestNotFound: .notFound
    case .noConnection: .noInternetConnection
    }
  }

  private func mapValidationError(_ error: Error, for authorizationRequest: AuthorizationRequest) -> AuthorizationRequestError {
    AuthorizationRequestError(validationError: error, responseURL: authorizationRequest.responseUri, state: authorizationRequest.state)
  }
}

// MARK: - AuthorizationRequestServiceError

enum AuthorizationRequestServiceError: String, AppError {
  case invalidClientId = "RQ400"

  var failureReason: String? {
    switch self {
    case .invalidClientId: "Client identifier of presentation URL and authorization request do not match"
    }
  }
}
