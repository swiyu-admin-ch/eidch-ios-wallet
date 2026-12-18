import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity
@testable import BITTestingCore

@Suite(.container)
struct DeleteAllActivityUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = ActivityRepositoryProtocolSpy()
    Container.shared.activityRepository.register { repository }
    self.repository = repository
    useCase = DeleteAllActivitiesUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_deletesEveryActivity() async throws {
    try await useCase()

    #expect(repository.deleteAllCallsCount == 1)
  }

  @Test
  func callAsFunction_repositoryFails_throws() async {
    repository.deleteAllThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase()
    }
  }

  // MARK: Private

  private let repository: ActivityRepositoryProtocolSpy
  private let useCase: DeleteAllActivitiesUseCase
}
