import BITCredentialShared
import FactoryKit
import Foundation
import Spyable

// MARK: - GetCredentialDetailUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetCredentialDetailUseCaseProtocol: Sendable {
  func callAsFunction(id: UUID) async throws -> CredentialProtocol
}

// MARK: - GetCredentialDetailUseCase

struct GetCredentialDetailUseCase: GetCredentialDetailUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(id: UUID) async throws -> CredentialProtocol {
    let credential = try await credentialRepository.get(id: id)
    guard let verifiableCredential = credential as? VerifiableCredential else {
      return await credentialRenderer.render(credential)
    }
    return await credentialRenderer.renderWithClaimsOrCard(verifiableCredential)
  }

  // MARK: Private

  @Injected(\.credentialRepository) private var credentialRepository
  @Injected(\.credentialRenderer) private var credentialRenderer
}
