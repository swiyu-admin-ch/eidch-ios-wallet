import BITCore
import BITJWT
import FactoryKit
import Foundation
import Spyable

// MARK: - AuthorizationRequestServiceProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AuthorizationRequestServiceProtocol: Sendable {
  func fetch(from url: URL) async throws -> (jws: AuthorizationRequestJWS, query: DcqlQuery, hasVerifiedQuery: Bool)
  func resolveQuery(for jws: AuthorizationRequestJWS, transport: PresentationTransport) async throws -> DcqlQuery
  func decline(url: URL, state: String?, with error: AuthorizationResponseErrorBody.Code) async throws -> PresentationResponse?
}

// MARK: - AuthorizationRequestService

struct AuthorizationRequestService: AuthorizationRequestServiceProtocol {

  // MARK: Internal

  func fetch(from url: URL) async throws -> (jws: AuthorizationRequestJWS, query: DcqlQuery, hasVerifiedQuery: Bool) {
    let requestURL: AuthorizationRequestUrl
    let jws: AuthorizationRequestJWS
    do {
      requestURL = try urlParser.parse(url)
      jws = try await repository.fetch(from: requestURL.url)
    } catch let error as AuthorizationRequestDecodingError {
      throw error
    } catch {
      throw mapError(error)
    }

    do {
      try validate(jws.payload, for: requestURL)
      let (query, hasVerifiedQuery) = try await validatedQuery(for: jws, transport: .network)
      return (jws, query, hasVerifiedQuery)
    } catch {
      throw AuthorizationRequestError(validationError: error, responseURL: jws.payload.responseUri, state: jws.payload.state)
    }
  }

  func resolveQuery(for jws: AuthorizationRequestJWS, transport: PresentationTransport) async throws -> DcqlQuery {
    try await validatedQuery(for: jws, transport: transport).query
  }

  func decline(url: URL, state: String?, with error: AuthorizationResponseErrorBody.Code) async throws -> PresentationResponse? {
    try await repository.decline(url: url, state: state, with: error)
  }

  // MARK: Private

  @Injected(\.authorizationRequestUrlParser) private var urlParser
  @Injected(\.openID4VPRepository) private var repository
  @Injected(\.authorizationRequestValidator) private var authorizationRequestValidator
  @Injected(\.trustStatementValidator) private var trustStatementValidator

  private func validatedQuery(for jws: AuthorizationRequestJWS, transport: PresentationTransport) async throws -> (query: DcqlQuery, hasVerifiedQuery: Bool) {
    try await authorizationRequestValidator.validate(jws, transport: transport)
    let result: (query: DcqlQuery, hasVerifiedQuery: Bool)
    switch transport {
    case .network:
      result = try await resolveNetworkQuery(in: jws.payload)
    case .proximity:
      guard let query = jws.payload.dcqlQuery else { throw AuthorizationRequestDecodingError.missingDcqlQuery }
      result = (query, true)
    }
    try jws.payload.validateState(for: result.query)
    return result
  }

  private func resolveNetworkQuery(in request: AuthorizationRequest) async throws -> (query: DcqlQuery, hasVerifiedQuery: Bool) {
    let did = request.clientIdentifier.clientId.normalizedDid()
    let statements = request.verificationQueryPublicStatements.filter { request.scope == nil || $0.payload.request.scope == request.scope }
    for statement in statements {
      let statementQuery = statement.payload.request.dcqlQuery
      if let inlineQuery = request.dcqlQuery, !inlineQuery.matches(statementQuery) { continue }
      guard (try? await trustStatementValidator.validate(statement, for: did)) != nil else { continue }
      return (request.dcqlQuery ?? statementQuery, true)
    }
    guard let query = request.dcqlQuery ?? statements.first?.payload.request.dcqlQuery else {
      throw AuthorizationRequestDecodingError.missingDcqlQuery
    }
    return (query, false)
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
