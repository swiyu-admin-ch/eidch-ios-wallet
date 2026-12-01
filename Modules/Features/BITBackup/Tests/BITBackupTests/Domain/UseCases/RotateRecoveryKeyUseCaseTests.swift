import FactoryKit
import FactoryTesting
import Testing
@testable import BITBackup
@testable import BITTestingCore

@Suite(.container)
struct RotateRecoveryKeyUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = BackupRepositoryProtocolSpy()
    self.repository = repository
    Container.shared.backupRepository.register { repository }
    useCase = RotateRecoveryKeyUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success() async throws {
    repository.rotateRecoveryKeyReturnValue = "89ABCDEF-0123-4567-89AB-CDEF01234567"

    let key = try await useCase()

    #expect(key == repository.rotateRecoveryKeyReturnValue)
    #expect(repository.rotateRecoveryKeyCallsCount == 1)
  }

  @Test
  func callAsFunction_repositoryThrows_throws() async {
    repository.rotateRecoveryKeyThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase()
    }
  }

  // MARK: Private

  private let repository: BackupRepositoryProtocolSpy
  private let useCase: RotateRecoveryKeyUseCaseProtocol
}
