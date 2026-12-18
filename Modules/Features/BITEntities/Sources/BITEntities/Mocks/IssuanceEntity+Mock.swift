#if DEBUG
import Foundation
import RealmSwift
@testable import BITCore

extension IssuanceEntity {
  public struct Mock {
    public static func create(
      id: UUID = UUID(),
      batch: BatchEntity? = nil,
      statusListState: BatchItemEntity.StatusListState = .unknown,
      createdAt: Date = Date())
      -> IssuanceEntity
    {
      let entity = IssuanceEntity()
      entity.id = id
      entity.batch = batch
      entity.statusListState = statusListState
      entity.createdAt = createdAt
      return entity
    }
  }
}
#endif
