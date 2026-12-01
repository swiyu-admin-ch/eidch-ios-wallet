import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITBackup
@testable import BITTestingCore

@Suite(.container)
struct GetLastBackupDateUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = BackupRepositoryProtocolSpy()
    self.repository = repository
    Container.shared.backupRepository.register { repository }
    useCase = GetLastBackupDateUseCase()
  }

  // MARK: Internal

  @Test(arguments: [nil, Date(timeIntervalSince1970: 1_750_000_000)])
  func callAsFunction_returnsLastBackupDate(_ date: Date?) async throws {
    repository.getLastCreatedAtReturnValue = date

    let lastCreatedAt = try await useCase()

    #expect(lastCreatedAt == date)
    #expect(repository.getLastCreatedAtCallsCount == 1)
  }

  @Test
  func callAsFunction_repositoryThrows_throws() async {
    repository.getLastCreatedAtThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase()
    }
  }

  // MARK: Private

  private let repository: BackupRepositoryProtocolSpy
  private let useCase: GetLastBackupDateUseCaseProtocol
}
