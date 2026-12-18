import BITCredential
import BITCredentialShared
import FactoryKit
import Foundation
import Spyable

// MARK: - IssueCredentialUseCaseProtocol

@Spyable
@MainActor
protocol IssueCredentialUseCaseProtocol {
  func callAsFunction(context: CredentialIssuanceContext, transactionCode: String?) async throws -> IssuanceResult
}

// MARK: - IssueCredentialUseCase

@MainActor
struct IssueCredentialUseCase: IssueCredentialUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(context: CredentialIssuanceContext, transactionCode: String?) async throws -> IssuanceResult {
    let credential = try await fetchCredentialUseCase(context: context, transactionCode: transactionCode)

    if let verifiableCredential = credential as? VerifiableCredential {
      return await .credential(credentialRenderer.renderWithClaimsOrCard(verifiableCredential))
    }

    if let deferredCredential = credential as? DeferredCredential {
      try await credentialRepository.create(deferredCredential: deferredCredential)
      return .deferred
    }

    throw ProcessInvitationUseCaseError.invalidCredential
  }

  // MARK: Private

  @Injected(\.fetchCredentialUseCase) private var fetchCredentialUseCase
  @Injected(\.credentialRepository) private var credentialRepository
  @Injected(\.credentialRenderer) private var credentialRenderer
}
