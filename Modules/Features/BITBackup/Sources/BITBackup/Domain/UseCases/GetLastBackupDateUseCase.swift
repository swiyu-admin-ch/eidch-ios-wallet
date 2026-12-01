import FactoryKit
import Foundation
import Spyable

// MARK: - GetLastBackupDateUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetLastBackupDateUseCaseProtocol: Sendable {
  func callAsFunction() async throws -> Date?
}

// MARK: - GetLastBackupDateUseCase

struct GetLastBackupDateUseCase: GetLastBackupDateUseCaseProtocol {

  func callAsFunction() async throws -> Date? {
    try backupRepository.getLastCreatedAt()
  }

  @Injected(\.backupRepository) private var backupRepository: BackupRepositoryProtocol
}
