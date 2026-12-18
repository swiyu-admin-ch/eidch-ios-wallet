import BITCore
import BITCredential
import BITJWT
import BITOpenID
import BITPresentation
import FactoryKit
import Foundation
import Spyable

// MARK: - StartProximityEngagementUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol StartProximityEngagementUseCaseProtocol: Sendable {
  func callAsFunction(qrCode: String?) -> AsyncThrowingStream<ProximityEngagementEvent, Error>
}

extension StartProximityEngagementUseCaseProtocol {
  func callAsFunction() -> AsyncThrowingStream<ProximityEngagementEvent, Error> {
    callAsFunction(qrCode: nil)
  }
}

// MARK: - ProximityEngagementEvent

public enum ProximityEngagementEvent: Equatable, Sendable {
  case qrCode(String)
  case request(AuthorizationRequestContext)
}

// MARK: - StartProximityEngagementUseCase

struct StartProximityEngagementUseCase: StartProximityEngagementUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(qrCode: String?) -> AsyncThrowingStream<ProximityEngagementEvent, Error> {
    let stream = if let qrCode {
      repository.startEngagementReverse(qrCode: qrCode)
    } else {
      repository.startEngagement()
    }
    return AsyncThrowingStream { continuation in
      let task = Task {
        do {
          for try await update in stream {
            try await continuation.yield(mapToEvent(update: update))
          }
          continuation.finish()
        } catch {
          continuation.finish(throwing: error)
        }
      }
      continuation.onTermination = { _ in task.cancel() }
    }
  }

  // MARK: Private

  @Injected(\.proximityPresentationRepository) private var repository: ProximityPresentationRepositoryProtocol
  @Injected(\.getCompatibleCredentialsUseCase) private var getCompatibleCredentialsUseCase: GetCompatibleCredentialsUseCaseProtocol
  @Injected(\.jwsDecoder) private var jwsDecoder: JWSDecoderProtocol
  @Injected(\.authorizationRequestService) private var authorizationRequestService: AuthorizationRequestServiceProtocol

  private func makeContext(from parJwt: String, withOrigin: String?) async throws -> AuthorizationRequestContext {
    let (authorizationRequest, query) = try await validatedAuthorizationRequest(from: parJwt)

    try validateOrigin(withOrigin, in: authorizationRequest)

    let compatibleCredentials = try await getCompatibleCredentialsUseCase(using: query)

    // At this point, we trust the check app
    let context = AuthorizationRequestContext(
      authorizationRequestJWS: authorizationRequest,
      compatibleCredentials: compatibleCredentials,
      transport: .proximity,
      origin: withOrigin)
    context.actorCompliance = .compliant
    return context
  }

  private func validateOrigin(_ origin: String?, in authorizationRequest: AuthorizationRequestJWS) throws {
    guard
      let origin,
      let expectedOrigins = authorizationRequest.payload.expectedOrigins,
      expectedOrigins.contains(origin)
    else {
      repository.decline()
      throw StartProximityEngagementUseCaseError.invalidRequest(AuthorizationResponseErrorBody.Code.invalidRequest.rawValue)
    }
  }

  private func validatedAuthorizationRequest(from parJwt: String) async throws -> (jws: AuthorizationRequestJWS, query: DcqlQuery) {
    do {
      let authorizationRequest = try jwsDecoder.decode(AuthorizationRequestJWT.self, from: Data(parJwt.utf8))
      let query = try await authorizationRequestService.resolveQuery(for: authorizationRequest, transport: .proximity)
      return (authorizationRequest, query)
    } catch {
      repository.decline()
      if let decodingError = error as? AuthorizationRequestDecodingError { throw decodingError }
      switch AuthorizationRequestError(validationError: error, responseURL: nil, state: nil) {
      case .transactionDataNotSupported(_, _, let responseError):
        throw StartProximityEngagementUseCaseError.transactionDataNotSupported(responseError.rawValue)
      case .unknownRegistry:
        throw StartProximityEngagementUseCaseError.unknownRegistry
      default:
        throw StartProximityEngagementUseCaseError.invalidRequest(AuthorizationResponseErrorBody.Code.invalidRequest.rawValue)
      }
    }
  }

  private func mapToEvent(update: ProximityEngagementUpdate) async throws -> ProximityEngagementEvent {
    switch update {
    case .qrCode(let qrCode):
      .qrCode(qrCode)
    case .request(let authorizationRequest, let origin):
      try .request(await makeContext(from: authorizationRequest, withOrigin: origin))
    }
  }
}

// MARK: - StartProximityEngagementUseCaseError

enum StartProximityEngagementUseCaseError: AppError {
  case invalidRequest(String)
  case transactionDataNotSupported(String)
  case noInternetConnection
  case unknownRegistry
  case expired
  case notFound

  // MARK: Internal

  var code: String {
    switch self {
    case .invalidRequest: "EN000"
    case .transactionDataNotSupported: "EN001"
    case .noInternetConnection: "EN200"
    case .unknownRegistry: "EN400"
    case .expired: "EN401"
    case .notFound: "EN402"
    }
  }

  var failureReason: String? {
    switch self {
    case .invalidRequest: "Authorization request from proximity is invalid"
    case .transactionDataNotSupported: "Transaction data is currently not supported in proximity authorization request"
    case .noInternetConnection: "No internet connection when fetching proximity authorization request"
    case .unknownRegistry: "Proximity authorization request signed by a DID from an unknown registry"
    case .expired: "Proximity authorization request is expired"
    case .notFound: "Proximity authorization request was not found by verifier"
    }
  }

  static func == (lhs: StartProximityEngagementUseCaseError, rhs: StartProximityEngagementUseCaseError) -> Bool {
    switch (lhs, rhs) {
    case (.invalidRequest, .invalidRequest): true
    case (.transactionDataNotSupported, .transactionDataNotSupported): true
    case (.noInternetConnection, .noInternetConnection): true
    case (.unknownRegistry, .unknownRegistry): true
    case (.expired, .expired): true
    case (.notFound, .notFound): true
    default: false
    }
  }
}
