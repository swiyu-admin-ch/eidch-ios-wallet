import BITCredentialShared
import FactoryKit
import Foundation
import Spyable

// MARK: - GetCredentialUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetCredentialUseCaseProtocol: Sendable {
  func callAsFunction(id: UUID) async throws -> CredentialProtocol
}

// MARK: - GetCredentialUseCase

struct GetCredentialUseCase: GetCredentialUseCaseProtocol {

  func callAsFunction(id: UUID) async throws -> CredentialProtocol {
    try await credentialRepository.get(id: id)
  }

  // MARK: Private

  @Injected(\.credentialRepository) private var credentialRepository
}
