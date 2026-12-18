#if DEBUG
import Foundation
import RealmSwift
@testable import BITCore

extension PresentationEntity: Mockable {
  public struct Mock {
    public static func create(
      id: UUID = UUID(),
      verifierDid: String = "did:example:verifier",
      state: State = .accepted,
      createdAt: Date = Date(),
      batchItems: [BatchItemPresentationEntity] = [],
      media: [MediaEntity] = [])
      -> PresentationEntity
    {
      let entity = PresentationEntity()
      entity.id = id
      entity.verifierDid = verifierDid
      entity.state = state
      entity.createdAt = createdAt
      entity.batchItems.append(objectsIn: batchItems)
      entity.media.append(objectsIn: media)
      return entity
    }
  }
}
#endif
