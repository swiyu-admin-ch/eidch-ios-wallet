import FactoryKit
import FactoryTesting
import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared
@testable import BITTestingCore

@Suite(.container)
struct GetEIDRequestCaseListUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = EIDRequestCaseRepositoryProtocolSpy()
    self.repository = repository

    Container.shared.eIDRequestCaseRepository.register { repository }
  }

  // MARK: Internal

  @Test
  func execute_success_sortsByPriorityAndPutsCasesWithoutStateLast() async throws {
    Container.shared.requestCasePriorityOrder.register { [.autoVerification, .issuing, .closed, .readyForOnlineSession, .inTargetWalletPairing, .readyForFinalEntitlementCheck, .inQueue, .refused, .expired, .cancelled, .agentReview] }
    repository.getAllReturnValue = mockEIDRequestCases
    let useCase = GetEIDRequestCaseListUseCase()

    let sortedArray: [EIDRequestCase] = [
      .Mock.sampleAVReady,
      .Mock.sampleInQueue,
      .Mock.sampleInQueueNoOnlineSessionStart,
      .Mock.sampleCancelled,
      .Mock.sampleWithoutState,
    ]

    let requestCases = try await useCase()

    #expect(requestCases == sortedArray)
  }

  @Test
  func execute_withoutPriorities_returnsAllCases() async throws {
    Container.shared.requestCasePriorityOrder.register { [] }
    repository.getAllReturnValue = mockEIDRequestCases
    let useCase = GetEIDRequestCaseListUseCase()

    let requestCases = try await useCase()

    #expect(requestCases.count == mockEIDRequestCases.count)
  }

  @Test
  func execute_repositoryFails_throws() async {
    repository.getAllThrowableError = TestingError.error
    let useCase = GetEIDRequestCaseListUseCase()

    await #expect(throws: TestingError.error) {
      try await useCase()
    }
  }

  // MARK: Private

  private let repository: EIDRequestCaseRepositoryProtocolSpy
  private let mockEIDRequestCases: [EIDRequestCase] = [
    .Mock.sampleAVReady,
    .Mock.sampleInQueue,
    .Mock.sampleInQueueNoOnlineSessionStart,
    .Mock.sampleWithoutState,
    .Mock.sampleCancelled,
  ]
}
