#if DEBUG
import Foundation
import RealmSwift
@testable import BITCore

extension BatchEntity: Mockable {
  public struct Mock {
    public static func create(
      id: UUID = UUID(),
      format: Format = .dcSdJwt,
      validFrom: Date? = nil,
      validUntil: Date? = nil,
      state: State = .accepted,
      transactionId: String? = nil,
      deferredPollingInterval: Int? = nil,
      createdAt: Date = Date(),
      items: [BatchItemEntity] = [BatchItemEntity.Mock.create()],
      media: [MediaEntity] = [])
      -> BatchEntity
    {
      let entity = BatchEntity()
      entity.id = id
      entity.format = format
      entity.validFrom = validFrom
      entity.validUntil = validUntil
      entity.state = state
      entity.transactionId = transactionId
      entity.deferredPollingInterval = deferredPollingInterval
      entity.createdAt = createdAt
      entity.items.append(objectsIn: items)
      entity.media.append(objectsIn: media)
      return entity
    }
  }
}
#endif
