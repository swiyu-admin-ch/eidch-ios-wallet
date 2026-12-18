#if DEBUG
import Foundation
import RealmSwift
@testable import BITCore

extension BatchItemPresentationEntity: Mockable {
  public struct Mock {
    public static func create(
      batchItem: BatchItemEntity? = nil,
      statusListState: BatchItemEntity.StatusListState = .unknown,
      createdAt: Date = Date())
      -> BatchItemPresentationEntity
    {
      let entity = BatchItemPresentationEntity()
      entity.batchItem = batchItem
      entity.statusListState = statusListState
      entity.createdAt = createdAt
      return entity
    }
  }
}
#endif
