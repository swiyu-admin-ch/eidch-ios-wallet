import BITActivity
import BITCredentialShared
import FactoryKit
import Foundation
import Spyable

// MARK: - AcceptCredentialUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AcceptCredentialUseCaseProtocol: Sendable {
  @discardableResult
  func callAsFunction(_ credential: VerifiableCredential, complianceStatement: Data?) async throws -> VerifiableCredential
}

// MARK: - AcceptCredentialUseCase

struct AcceptCredentialUseCase: AcceptCredentialUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(_ credential: VerifiableCredential, complianceStatement: Data?) async throws -> VerifiableCredential {
    try await credentialRepository.accept(
      credentialId: credential.id,
      recordsHistory: isActivityHistoryEnabled(),
      complianceStatement: complianceStatement)
  }

  // MARK: Private

  @Injected(\.credentialRepository) private var credentialRepository

  private func isActivityHistoryEnabled() -> Bool {
    let getActivityHistoryEnabledSubject = Container.shared.getActivityHistoryEnabledSubjectUseCase()
    return getActivityHistoryEnabledSubject().value
  }
}
