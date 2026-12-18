import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity
@testable import BITTestingCore

@Suite(.container)
struct GetCredentialActivitiesUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = ActivityRepositoryProtocolSpy()
    repository.isActivityHistoryEnabledReturnValue = true
    repository.getAllForLimitReturnValue = [Self.presentationRecord, Self.issuanceRecord]
    let actorDisplayRenderer = ActivityActorDisplayRendererProtocolSpy()
    actorDisplayRenderer.issuerDisplaysBatchIdReturnValue = [Self.issuerDisplay]
    actorDisplayRenderer.verifierDisplaysRequestObjectReturnValue = [Self.verifierDisplay]
    Container.shared.activityRepository.register { repository }
    Container.shared.activityActorDisplayRenderer.register { actorDisplayRenderer }

    self.repository = repository
    self.actorDisplayRenderer = actorDisplayRenderer
    useCase = GetCredentialActivitiesUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_returnsTheRecordsWithTheirActorDisplay() async throws {
    let items = try await useCase(for: Self.credentialId, limit: 2)

    #expect(items == [
      ActivityListItem(id: Self.presentationRecord.id, type: .presentationAccepted, createdAt: Self.presentationRecord.createdAt, actorDisplay: Self.verifierDisplay),
      ActivityListItem(id: Self.issuanceRecord.id, type: .issuance, createdAt: Self.issuanceRecord.createdAt, actorDisplay: Self.issuerDisplay),
    ])
    #expect(repository.getAllForLimitReceivedArguments?.credentialId == Self.credentialId)
    #expect(repository.getAllForLimitReceivedArguments?.limit == 2)
    #expect(actorDisplayRenderer.issuerDisplaysBatchIdReceivedBatchId == Self.batchId)
    #expect(actorDisplayRenderer.verifierDisplaysRequestObjectReceivedRequestObject == Self.requestObject)
  }

  @Test
  func callAsFunction_noLimit_asksForEveryRecord() async throws {
    _ = try await useCase(for: Self.credentialId)

    #expect(repository.getAllForLimitReceivedArguments?.limit == Int.max)
  }

  @Test
  func callAsFunction_historyDisabled_returnsNothingWithoutReading() async throws {
    repository.isActivityHistoryEnabledReturnValue = false

    let items = try await useCase(for: Self.credentialId)

    #expect(items.isEmpty)
    #expect(repository.getAllForLimitCallsCount == 0)
  }

  @Test
  func callAsFunction_actorDisplaysFail_returnsTheItemsWithoutActor() async throws {
    actorDisplayRenderer.issuerDisplaysBatchIdThrowableError = TestingError.error
    actorDisplayRenderer.verifierDisplaysRequestObjectThrowableError = TestingError.error

    let items = try await useCase(for: Self.credentialId)

    #expect(items.map(\.id) == [Self.presentationRecord.id, Self.issuanceRecord.id])
    #expect(items.allSatisfy { $0.actorDisplay == nil })
  }

  @Test
  func callAsFunction_presentationWithoutRequestObject_hasNoActor() async throws {
    let record = ActivityRecord(id: UUID(), type: .presentationDeclined, createdAt: Date(), actor: .verifier(requestObject: nil))
    repository.getAllForLimitReturnValue = [record]

    let items = try await useCase(for: Self.credentialId)

    #expect(items.map(\.actorDisplay) == [nil])
    #expect(actorDisplayRenderer.verifierDisplaysRequestObjectCallsCount == 0)
  }

  @Test
  func callAsFunction_repositoryFails_throws() async {
    repository.getAllForLimitThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(for: Self.credentialId)
    }
  }

  @Test
  func callAsFunction_historyFlagFails_throws() async {
    repository.isActivityHistoryEnabledThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(for: Self.credentialId)
    }
  }

  // MARK: Private

  private static let credentialId = UUID()
  private static let batchId = UUID()
  private static let requestObject = Data("request".utf8)
  private static let issuerDisplay = ActivityActorDisplay(name: "Issuer", locale: "en-CH")
  private static let verifierDisplay = ActivityActorDisplay(name: "Verifier", locale: "en-CH")
  private static let issuanceRecord = ActivityRecord(
    id: UUID(),
    type: .issuance,
    createdAt: Date(timeIntervalSinceReferenceDate: 1),
    actor: .issuer(batchId: batchId))
  private static let presentationRecord = ActivityRecord(
    id: UUID(),
    type: .presentationAccepted,
    createdAt: Date(timeIntervalSinceReferenceDate: 2),
    actor: .verifier(requestObject: requestObject))

  private let repository: ActivityRepositoryProtocolSpy
  private let actorDisplayRenderer: ActivityActorDisplayRendererProtocolSpy
  private let useCase: GetCredentialActivitiesUseCase
}
