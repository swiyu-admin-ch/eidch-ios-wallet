import BITCredentialShared
import Foundation
import Spyable

// MARK: - ActivityListItemFactoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ActivityListItemFactoryProtocol: Sendable {
  func callAsFunction(_ record: ActivityRecord, actorDisplays: [ActivityActorDisplay]) -> ActivityListItem
}

// MARK: - ActivityListItemFactory

struct ActivityListItemFactory: ActivityListItemFactoryProtocol {
  func callAsFunction(_ record: ActivityRecord, actorDisplays: [ActivityActorDisplay]) -> ActivityListItem {
    ActivityListItem(
      id: record.id,
      type: record.type,
      createdAt: record.createdAt,
      actorDisplay: actorDisplays.findActorDisplayWithFallback())
  }
}
