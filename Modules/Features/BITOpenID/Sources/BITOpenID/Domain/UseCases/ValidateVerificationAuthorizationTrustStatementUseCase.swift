import BITClaimsPathPointer
import BITCore
import FactoryKit
import Spyable

// MARK: - ValidateVerificationAuthorizationTrustStatementUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ValidateVerificationAuthorizationTrustStatementUseCaseProtocol: Sendable {
  func callAsFunction(authorizationRequest: AuthorizationRequest, requestedClaims: [ClaimsPathPointer]) async throws
}

// MARK: - ValidateVerificationAuthorizationTrustStatementUseCaseError

public enum ValidateVerificationAuthorizationTrustStatementUseCaseError: AppError {
  case unauthorizedVerification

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
}

// MARK: - ValidateVerificationAuthorizationTrustStatementUseCase

struct ValidateVerificationAuthorizationTrustStatementUseCase: ValidateVerificationAuthorizationTrustStatementUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(authorizationRequest: AuthorizationRequest, requestedClaims: [ClaimsPathPointer]) async throws {
    var claimsToAuthorize = getProtectedClaims(requestedClaims)
    let verifierDid = authorizationRequest.clientIdentifier.clientId
    for statement in authorizationRequest.protectedVerificationAuthorizationTrustStatements {
      if claimsToAuthorize.isEmpty { return }
      if await isValid(statement, for: verifierDid) {
        claimsToAuthorize.removeAll(where: statement.payload.authorizedFields.contains)
      }
    }
    guard claimsToAuthorize.isEmpty else {
      throw ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification
    }
  }

  // MARK: Private

  @Injected(\.trustStatementValidator) private var trustStatementValidator
  @Injected(\.protectedVerificationClaims) private var protectedVerificationClaims

  private func getProtectedClaims(_ requestedClaims: [ClaimsPathPointer]) -> [String] {
    let requestedComponents = requestedClaims.joined()
    return protectedVerificationClaims.filter { requestedComponents.contains(.string($0)) }
  }

  private func isValid(_ statement: ProtectedVerificationAuthorizationTrustStatement, for verifierDid: String) async -> Bool {
    (try? await trustStatementValidator.validate(statement, for: verifierDid)) != nil
  }
}
