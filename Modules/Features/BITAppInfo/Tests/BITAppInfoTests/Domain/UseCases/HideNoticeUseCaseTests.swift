import FactoryKit
import FactoryTesting
import Foundation
import Spyable
import Testing
@testable import BITAppInfo
@testable import BITTestingCore

@Suite(.container)
struct HideNoticeUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = NoticeRepositoryProtocolSpy()
    Container.shared.noticeRepository.register { repository }
    self.repository = repository

    useCase = HideNoticeUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_passesArguments() async throws {
    try await useCase(idMock)

    #expect(repository.hideCallsCount == 1)
    #expect(repository.hideReceivedId == idMock)
  }

  @Test
  func callAsFunction_repositoryThrows_throws() async throws {
    repository.hideThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(idMock)
    }
  }

  // MARK: Private

  private let idMock = "idMock"

  private let repository: NoticeRepositoryProtocolSpy
  private let useCase: HideNoticeUseCaseProtocol
}
