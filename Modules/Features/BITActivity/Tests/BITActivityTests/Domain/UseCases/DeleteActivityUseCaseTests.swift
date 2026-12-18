import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity
@testable import BITTestingCore

@Suite(.container)
struct DeleteActivityUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = ActivityRepositoryProtocolSpy()
    Container.shared.activityRepository.register { repository }
    self.repository = repository
    useCase = DeleteActivityUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_deletesTheActivity() async throws {
    let id = UUID()

    try await useCase(id)

    #expect(repository.deleteCallsCount == 1)
    #expect(repository.deleteReceivedId == id)
  }

  @Test
  func callAsFunction_repositoryFails_throws() async {
    repository.deleteThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(UUID())
    }
  }

  // MARK: Private

  private let repository: ActivityRepositoryProtocolSpy
  private let useCase: DeleteActivityUseCase
}
