import BITCredentialShared
import FactoryKit
import Foundation
import Spyable

// MARK: - DeleteCredentialUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol DeleteCredentialUseCaseProtocol: Sendable {
  func execute(_ credential: CredentialProtocol) async throws
}

// MARK: - DeleteCredentialUseCase

struct DeleteCredentialUseCase: DeleteCredentialUseCaseProtocol {

  func execute(_ credential: CredentialProtocol) async throws {
    try await credentialRepository.delete(credential.id)
  }

  // MARK: Private

  @Injected(\.credentialRepository) private var credentialRepository

}
