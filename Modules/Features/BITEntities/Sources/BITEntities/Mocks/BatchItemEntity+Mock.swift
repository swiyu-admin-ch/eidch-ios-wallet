#if DEBUG
import Foundation
import RealmSwift
@testable import BITCore

extension BatchItemEntity: Mockable {
  public struct Mock {
    public static func create(
      id: UUID = UUID(),
      payload: Data? = Data("payload".utf8),
      keyBinding: KeyBindingEntity? = nil,
      statusListState: StatusListState = .unknown,
      presentationCount: Int = 0,
      createdAt: Date = Date())
      -> BatchItemEntity
    {
      let entity = BatchItemEntity()
      entity.id = id
      entity.payload = payload
      entity.keyBinding = keyBinding
      entity.statusListState = statusListState
      entity.presentationCount = presentationCount
      entity.createdAt = createdAt
      return entity
    }
  }
}
#endif
