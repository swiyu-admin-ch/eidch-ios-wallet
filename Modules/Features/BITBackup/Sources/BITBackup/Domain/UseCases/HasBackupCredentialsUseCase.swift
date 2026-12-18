import BITCredential
import FactoryKit
import Spyable

// MARK: - HasBackupCredentialsUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol HasBackupCredentialsUseCaseProtocol: Sendable {
  func callAsFunction() async throws -> Bool
}

// MARK: - HasBackupCredentialsUseCase

struct HasBackupCredentialsUseCase: HasBackupCredentialsUseCaseProtocol {

  // MARK: Internal

  func callAsFunction() async throws -> Bool {
    let credentials = try await credentialRepository.getAllAcceptedVerifiableCredentials()
    return !credentials.isEmpty
  }

  // MARK: Private

  @Injected(\.credentialRepository) private var credentialRepository
}
