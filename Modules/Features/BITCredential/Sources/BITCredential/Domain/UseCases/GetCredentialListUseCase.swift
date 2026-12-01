import BITCredentialShared
import FactoryKit
import Foundation
import Spyable

// MARK: - GetCredentialListUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetCredentialListUseCaseProtocol: Sendable {
  func callAsFunction() async throws -> [CredentialProtocol]
}

// MARK: - GetCredentialListUseCase

struct GetCredentialListUseCase: GetCredentialListUseCaseProtocol {

  func callAsFunction() async throws -> [CredentialProtocol] {
    try await credentialRepository.getAll()
  }

  // MARK: Private

  @Injected(\.credentialRepository) private var credentialRepository
}
