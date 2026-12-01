import FactoryKit
import FactoryTesting
import Testing
@testable import BITBackup
@testable import BITTestingCore

@Suite(.container)
struct GetRecoveryKeyUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = BackupRepositoryProtocolSpy()
    self.repository = repository
    Container.shared.backupRepository.register { repository }
    useCase = GetRecoveryKeyUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success() async throws {
    repository.getRecoveryKeyReturnValue = "01234567-89AB-4CDE-8F01-23456789ABCD"

    let recoveryKey = try await useCase()

    #expect(recoveryKey == repository.getRecoveryKeyReturnValue)
    #expect(repository.getRecoveryKeyCallsCount == 1)
  }

  @Test
  func callAsFunction_repositoryThrows_throws() async {
    repository.getRecoveryKeyThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase()
    }
  }

  // MARK: Private

  private let repository: BackupRepositoryProtocolSpy
  private let useCase: GetRecoveryKeyUseCaseProtocol
}
