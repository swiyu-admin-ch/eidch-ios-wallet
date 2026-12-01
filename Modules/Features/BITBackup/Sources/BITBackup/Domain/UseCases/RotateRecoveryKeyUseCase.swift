import FactoryKit
import Spyable

// MARK: - RotateRecoveryKeyUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol RotateRecoveryKeyUseCaseProtocol: Sendable {
  func callAsFunction() async throws -> String
}

// MARK: - RotateRecoveryKeyUseCase

struct RotateRecoveryKeyUseCase: RotateRecoveryKeyUseCaseProtocol {

  func callAsFunction() async throws -> String {
    try backupRepository.rotateRecoveryKey()
  }

  @Injected(\.backupRepository) private var backupRepository
}
