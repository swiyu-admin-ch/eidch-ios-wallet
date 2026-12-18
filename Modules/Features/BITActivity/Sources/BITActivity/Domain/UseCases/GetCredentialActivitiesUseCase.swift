import FactoryKit
import Foundation
import Spyable

// MARK: - GetCredentialActivitiesUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetCredentialActivitiesUseCaseProtocol: Sendable {
  func callAsFunction(for credentialId: UUID, limit: Int) async throws -> [ActivityListItem]
}

extension GetCredentialActivitiesUseCaseProtocol {
  public func callAsFunction(for credentialId: UUID) async throws -> [ActivityListItem] {
    try await callAsFunction(for: credentialId, limit: Int.max)
  }
}

// MARK: - GetCredentialActivitiesUseCase

struct GetCredentialActivitiesUseCase: GetCredentialActivitiesUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(for credentialId: UUID, limit: Int) async throws -> [ActivityListItem] {
    guard try activityRepository.isActivityHistoryEnabled() else { return [] }

    var items = [ActivityListItem]()
    for record in try await activityRepository.getAll(for: credentialId, limit: limit) {
      await items.append(activityListItemFactory(record, actorDisplays: actorDisplays(of: record)))
    }
    return items
  }

  // MARK: Private

  @Injected(\.activityRepository) private var activityRepository
  @Injected(\.activityActorDisplayRenderer) private var activityActorDisplayRenderer
  @Injected(\.activityListItemFactory) private var activityListItemFactory

  private func actorDisplays(of record: ActivityRecord) async -> [ActivityActorDisplay] {
    switch record.actor {
    case .issuer(let batchId):
      (try? await activityActorDisplayRenderer.issuerDisplays(batchId: batchId)) ?? []
    case .verifier(let requestObject?):
      (try? await activityActorDisplayRenderer.verifierDisplays(requestObject: requestObject)) ?? []
    case .verifier(nil):
      []
    }
  }
}
