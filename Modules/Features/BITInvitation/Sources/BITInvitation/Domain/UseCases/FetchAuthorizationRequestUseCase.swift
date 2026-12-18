import BITCore
import BITCredential
import BITNonCompliance
import BITOpenID
import BITPresentation
import FactoryKit
import Foundation
import Spyable

// MARK: - FetchAuthorizationRequestUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol FetchAuthorizationRequestUseCaseProtocol: Sendable {
  func callAsFunction(url: URL) async throws -> AuthorizationRequestContext
}

// MARK: - FetchAuthorizationRequestUseCase

struct FetchAuthorizationRequestUseCase: FetchAuthorizationRequestUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(url: URL) async throws -> AuthorizationRequestContext {
    let (request, query, hasVerifiedQuery) = try await fetchRequest(from: url)
    try await validateActor(in: request.payload)
    let compatibleCredentials = try await getCompatibleCredentialsUseCase(using: query)
    return await createContext(authorizationRequestJWS: request, compatibleCredentials: compatibleCredentials, hasVerifiedQuery: hasVerifiedQuery)
  }

  // MARK: Private

  @Injected(\.authorizationRequestService) private var authorizationRequestService
  @Injected(\.getCompatibleCredentialsUseCase) private var getCompatibleCredentialsUseCase
  @Injected(\.nonComplianceRepository) private var nonComplianceRepository: NonComplianceRepositoryProtocol
  @Injected(\.actorIdentityValidator) private var actorIdentityValidator

  private func fetchRequest(from url: URL) async throws -> (jws: AuthorizationRequestJWS, query: DcqlQuery, hasVerifiedQuery: Bool) {
    do {
      return try await authorizationRequestService.fetch(from: url)
    } catch let error as AuthorizationRequestDecodingError {
      throw error
    } catch let error as AuthorizationRequestError {
      switch error {
      case .invalidRequestUrl:
        throw FetchAuthorizationRequestUseCaseError.invalidUrl
      case .expired:
        throw FetchAuthorizationRequestUseCaseError.expired
      case .invalid(let responseUri, let state, let responseError):
        let presentationResponse = try await decline(url: responseUri, state: state, with: responseError)
        throw FetchAuthorizationRequestUseCaseError.invalidRequest(
          responseError.rawValue,
          presentationResponse: presentationResponse)
      case .transactionDataNotSupported(let responseUri, let state, let responseError):
        let presentationResponse = try await decline(url: responseUri, state: state, with: responseError)
        throw FetchAuthorizationRequestUseCaseError.transactionDataNotSupported(
          responseError.rawValue,
          presentationResponse: presentationResponse)
      case .unknownRegistry(let responseUri, let state, let responseError):
        let presentationResponse = try await decline(url: responseUri, state: state, with: responseError)
        throw FetchAuthorizationRequestUseCaseError.unknownRegistry(presentationResponse: presentationResponse)
      case .notFound:
        throw FetchAuthorizationRequestUseCaseError.notFound
      case .noInternetConnection:
        throw FetchAuthorizationRequestUseCaseError.noInternetConnection
      }
    } catch {
      throw FetchAuthorizationRequestUseCaseError.invalidRequest(error.localizedDescription)
    }
  }

  private func createContext(authorizationRequestJWS: AuthorizationRequestJWS, compatibleCredentials: [CompatibleCredential], hasVerifiedQuery: Bool) async -> AuthorizationRequestContext {
    let context = AuthorizationRequestContext(authorizationRequestJWS: authorizationRequestJWS, compatibleCredentials: compatibleCredentials, hasVerifiedQuery: hasVerifiedQuery)
    let check = await fetchActorCompliance(for: authorizationRequestJWS.payload.clientIdentifier.clientId)
    context.actorCompliance = check.compliance
    context.nonComplianceStatement = check.statement
    return context
  }

  private func validateActor(in authorizationRequest: AuthorizationRequest) async throws {
    do {
      guard let idTS = authorizationRequest.identityTrustStatement else { throw GovernanceError.unverifiedActor }
      try await actorIdentityValidator.validate(idTS, for: authorizationRequest.clientIdentifier.clientId)
    } catch GovernanceError.unverifiedActor {
      let presentationResponse = try await decline(url: authorizationRequest.responseUri, state: authorizationRequest.state, with: .accessDenied)
      throw FetchAuthorizationRequestUseCaseError.unverifiedActor(presentationResponse: presentationResponse)
    } catch GovernanceError.unknownRegistry {
      let presentationResponse = try await decline(url: authorizationRequest.responseUri, state: authorizationRequest.state, with: .accessDenied)
      throw FetchAuthorizationRequestUseCaseError.unknownRegistry(presentationResponse: presentationResponse)
    }
  }

  private func decline(url: URL?, state: String?, with error: AuthorizationResponseErrorBody.Code) async throws -> PresentationResponse? {
    guard let url else { return nil }
    do {
      return try await authorizationRequestService.decline(url: url, state: state, with: error)
    } catch let error as PresentationResponseValidationError {
      throw error
    } catch {
      return nil
    }
  }

  private func fetchActorCompliance(for subjectDid: String) async -> ActorComplianceResult {
    (try? await nonComplianceRepository.fetchActorCompliance(for: subjectDid)) ?? .unavailable
  }
}

// MARK: - FetchAuthorizationRequestUseCaseError

enum FetchAuthorizationRequestUseCaseError: AppError {
  case invalidRequest(String, presentationResponse: PresentationResponse? = nil)
  case transactionDataNotSupported(String, presentationResponse: PresentationResponse? = nil)
  case noInternetConnection
  case invalidUrl
  case unverifiedActor(presentationResponse: PresentationResponse? = nil)
  case unknownRegistry(presentationResponse: PresentationResponse? = nil)
  case expired
  case notFound

  // MARK: Internal

  var presentationResponse: PresentationResponse? {
    switch self {
    case .invalidRequest(_, let presentationResponse),
         .transactionDataNotSupported(_, let presentationResponse),
         .unknownRegistry(let presentationResponse),
         .unverifiedActor(let presentationResponse):
      presentationResponse
    default:
      nil
    }
  }

  var code: String {
    switch self {
    case .invalidRequest: "FR000"
    case .transactionDataNotSupported: "FR001"
    case .noInternetConnection: "FR200"
    case .invalidUrl: "FR400"
    case .unverifiedActor: "FR401"
    case .unknownRegistry: "FR402"
    case .expired: "FR403"
    case .notFound: "FR404"
    }
  }

  var failureReason: String? {
    switch self {
    case .invalidRequest: "Authorization request is invalid"
    case .transactionDataNotSupported: "Transaction data is currently not supported in authorization request"
    case .noInternetConnection: "No internet connection when fetching authorization request"
    case .invalidUrl: "URL of authorization request is invalid"
    case .unverifiedActor: "Authorization request received from unverified actor"
    case .unknownRegistry: "Authorization request signed by a DID from an unknown registry"
    case .expired: "Authorization request is expired"
    case .notFound: "Authorization request was not found by verifier"
    }
  }

  static func == (lhs: FetchAuthorizationRequestUseCaseError, rhs: FetchAuthorizationRequestUseCaseError) -> Bool {
    switch (lhs, rhs) {
    case (.invalidRequest, .invalidRequest): true
    case (.transactionDataNotSupported, .transactionDataNotSupported): true
    case (.noInternetConnection, .noInternetConnection): true
    case (.invalidUrl, .invalidUrl): true
    case (.unverifiedActor, .unverifiedActor): true
    case (.unknownRegistry, .unknownRegistry): true
    case (.expired, .expired): true
    case (.notFound, .notFound): true
    default: false
    }
  }
}
