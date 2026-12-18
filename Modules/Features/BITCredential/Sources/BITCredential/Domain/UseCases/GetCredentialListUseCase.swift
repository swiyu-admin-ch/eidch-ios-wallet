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

  // MARK: Internal

  func callAsFunction() async throws -> [CredentialProtocol] {
    let credentials = try await credentialRepository.getAll()
    let renderer = credentialRenderer
    return await withTaskGroup(of: (Int, any CredentialProtocol).self) { group in
      for (index, credential) in credentials.enumerated() {
        group.addTask { await (index, renderer.render(credential)) }
      }
      var rendered = credentials
      for await (index, credential) in group {
        rendered[index] = credential
      }
      return rendered
    }
  }

  // MARK: Private

  @Injected(\.credentialRepository) private var credentialRepository
  @Injected(\.credentialRenderer) private var credentialRenderer
}
