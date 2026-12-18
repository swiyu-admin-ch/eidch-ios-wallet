import BITCore
import FactoryKit
import Foundation
import RealmSwift

// MARK: - IssuanceEntity

public class IssuanceEntity: Object {

  @Persisted(primaryKey: true) public var id: UUID
  @Persisted public var batch: BatchEntity?
  @Persisted public var statusListState = BatchItemEntity.StatusListState.unknown
  @Persisted public var createdAt = Date()
}

extension IssuanceEntity {

  public convenience init(batch: BatchEntity, statusListState: BatchItemEntity.StatusListState) {
    self.init()
    id = UUID()
    self.batch = batch
    self.statusListState = statusListState
    createdAt = Container.shared.currentDate()
  }
}
