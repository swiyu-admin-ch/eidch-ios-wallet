import FactoryKit
import FactoryTesting
import Foundation
import Spyable
import Testing
@testable import BITAppInfo
@testable import BITTestingCore

@Suite(.container)
struct GetNoticesUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = NoticeRepositoryProtocolSpy()
    Container.shared.noticeRepository.register { repository }
    self.repository = repository

    repository.getAllReturnValue = notices

    useCase = GetNoticesUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_returnsList() async throws {
    let result = try await useCase()

    #expect(result == notices)
    #expect(repository.getAllCallsCount == 1)
  }

  @Test
  func callAsFunction_repositoryThrows_throws() async throws {
    repository.getAllThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase()
    }
  }

  // MARK: Private

  private let notices: [Notice] = [.Mock.sample, .Mock.showIfNoEntry]

  private let repository: NoticeRepositoryProtocolSpy
  private let useCase: GetNoticesUseCaseProtocol
}
