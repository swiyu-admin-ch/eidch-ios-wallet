import BITCredentialShared
import FactoryKit
import Foundation
import Spyable

// MARK: - GetCredentialIssuanceSummaryUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol GetCredentialIssuanceSummaryUseCaseProtocol: Sendable {
  func callAsFunction(for credentialId: UUID) async throws -> CredentialIssuanceSummary
}

// MARK: - GetCredentialIssuanceSummaryUseCase

struct GetCredentialIssuanceSummaryUseCase: GetCredentialIssuanceSummaryUseCaseProtocol {

  func callAsFunction(for credentialId: UUID) async throws -> CredentialIssuanceSummary {
    try await credentialRepository.getIssuanceSummary(id: credentialId)
  }

  // MARK: Private

  @Injected(\.credentialRepository) private var credentialRepository: CredentialRepositoryProtocol
}
