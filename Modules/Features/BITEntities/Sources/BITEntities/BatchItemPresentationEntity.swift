import BITCore
import FactoryKit
import Foundation
import RealmSwift

// MARK: - BatchItemPresentationEntity

public class BatchItemPresentationEntity: EmbeddedObject {

  @Persisted public var batchItem: BatchItemEntity?
  @Persisted public var statusListState = BatchItemEntity.StatusListState.unknown
  @Persisted public var createdAt = Date()
}

extension BatchItemPresentationEntity {

  public convenience init(_ batchItem: BatchItemEntity) {
    self.init()
    self.batchItem = batchItem
    statusListState = batchItem.statusListState
    createdAt = Container.shared.currentDate()
  }
}
