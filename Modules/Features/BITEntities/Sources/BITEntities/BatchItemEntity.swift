import Foundation
import RealmSwift

public class BatchItemEntity: Object {

  public enum StatusListState: String, PersistableEnum, Sendable {
    case valid
    case suspended
    case revoked
    case unknown
  }

  @Persisted(primaryKey: true) public var id: UUID
  @Persisted public var payload: Data?
  @Persisted public var keyBinding: KeyBindingEntity?
  @Persisted public var statusListState = StatusListState.unknown
  @Persisted public var presentationCount = 0
  @Persisted public var createdAt = Date()

  @Persisted(originProperty: "items")
  public var batch: LinkingObjects<BatchEntity>
}
