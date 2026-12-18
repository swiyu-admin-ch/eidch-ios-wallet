import Foundation

public struct ActivityRecord: Identifiable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(id: UUID, type: ActivityType, createdAt: Date, actor: Actor) {
    self.id = id
    self.type = type
    self.createdAt = createdAt
    self.actor = actor
  }

  // MARK: Public

  public enum Actor: Equatable, Sendable {
    case issuer(batchId: UUID)
    case verifier(requestObject: Data?)
  }

  public let id: UUID
  public let type: ActivityType
  public let createdAt: Date
  public let actor: Actor
}
