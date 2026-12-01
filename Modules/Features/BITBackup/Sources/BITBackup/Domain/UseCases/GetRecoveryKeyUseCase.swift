import FactoryKit
import Spyable

// MARK: - GetRecoveryKeyUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol GetRecoveryKeyUseCaseProtocol: Sendable {
  func callAsFunction() async throws -> String
}

// MARK: - GetRecoveryKeyUseCase

struct GetRecoveryKeyUseCase: GetRecoveryKeyUseCaseProtocol {

  func callAsFunction() async throws -> String {
    try backupRepository.getRecoveryKey()
  }

  @Injected(\.backupRepository) private var backupRepository
}
