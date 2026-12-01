import BITInvitation
import BITPresentation
import FactoryKit
import Foundation
import Spyable

// MARK: - GetLegalRepresentantAuthorizationRequestContextUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol GetLegalRepresentantAuthorizationRequestContextUseCaseProtocol: Sendable {
  func execute(for caseId: String) async throws -> AuthorizationRequestContext
}

// MARK: - GetLegalRepresentantAuthorizationRequestContextUseCase

struct GetLegalRepresentantAuthorizationRequestContextUseCase: GetLegalRepresentantAuthorizationRequestContextUseCaseProtocol {
  func execute(for caseId: String) async throws -> AuthorizationRequestContext {
    let url = try await legalRepresentantVerificationService.getURL(for: caseId)
    return try await fetchAuthorizationRequestUseCase(url: url)
  }

  @Injected(\.legalRepresentantVerificationService) private var legalRepresentantVerificationService
  @Injected(\.fetchAuthorizationRequestUseCase) private var fetchAuthorizationRequestUseCase
}
