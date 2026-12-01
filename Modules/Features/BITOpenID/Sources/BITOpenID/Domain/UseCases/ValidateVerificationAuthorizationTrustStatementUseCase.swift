import BITClaimsPathPointer
import BITCore
import FactoryKit
import Foundation
import Spyable

// MARK: - ValidateVerificationAuthorizationTrustStatementUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ValidateVerificationAuthorizationTrustStatementUseCaseProtocol: Sendable {
  func callAsFunction(authorizationRequest: AuthorizationRequest, requestedClaims: [ClaimsPathPointer]) async throws
}

// MARK: - ValidateVerificationAuthorizationTrustStatementUseCaseError

public enum ValidateVerificationAuthorizationTrustStatementUseCaseError: AppError {
  case unauthorizedVerification(presentationResponse: PresentationResponse? = nil)

  // MARK: Public

  public var code: String {
    switch self {
    case .unauthorizedVerification: "VV400"
    }
  }

  public var failureReason: String? {
    switch self {
    case .unauthorizedVerification: "Presentation authorization request asks for protected claims without ProtectedVerificationAuthorizationTrustStatement (pvaTS)"
    }
  }

  public static func == (lhs: ValidateVerificationAuthorizationTrustStatementUseCaseError, rhs: ValidateVerificationAuthorizationTrustStatementUseCaseError) -> Bool {
    switch (lhs, rhs) {
    case (.unauthorizedVerification, .unauthorizedVerification): true
    }
  }
}

// MARK: - ValidateVerificationAuthorizationTrustStatementUseCase

struct ValidateVerificationAuthorizationTrustStatementUseCase: ValidateVerificationAuthorizationTrustStatementUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(authorizationRequest: AuthorizationRequest, requestedClaims: [ClaimsPathPointer]) async throws {
    do {
      let protectedClaims = getProtectedClaims(requestedClaims)
      guard !protectedClaims.isEmpty else { return }

      guard
        let trustStatement = authorizationRequest.protectedVerificationAuthorizationTrustStatement,
        protectedClaims.allSatisfy(trustStatement.payload.authorizedFields.contains)
      else {
        throw GovernanceError.unauthorizedVerification
      }

      try await trustStatementValidator.validate(trustStatement, for: authorizationRequest.clientIdentifier.clientId)
    } catch {
      let presentationResponse = try await declineRequest(authorizationRequest)
      throw ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification(presentationResponse: presentationResponse)
    }
  }

  // MARK: Private

  @Injected(\.trustStatementValidator) private var trustStatementValidator
  @Injected(\.protectedVerificationClaims) private var protectedVerificationClaims
  @Injected(\.authorizationRequestService) private var authorizationRequestService

  private func getProtectedClaims(_ requestedClaims: [ClaimsPathPointer]) -> [String] {
    requestedClaims.flatMap { path in
      path.compactMap { component in
        if case .string(let string) = component, protectedVerificationClaims.contains(string) {
          return string
        }
        return nil
      }
    }.uniqued()
  }

  private func declineRequest(_ authorizationRequest: AuthorizationRequest) async throws -> PresentationResponse? {
    guard let url = authorizationRequest.responseUri else { return nil }

    do {
      return try await authorizationRequestService.decline(url: url, state: authorizationRequest.state, with: .accessDenied)
    } catch let error as PresentationResponseValidationError {
      throw error
    } catch {
      return nil
    }
  }
}
