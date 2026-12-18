#if DEBUG
import Foundation
import RealmSwift
@testable import BITCore

extension CredentialEntity: Mockable {
  public struct Mock {
    public static func create(
      id: UUID = UUID(),
      issuerUrl: String = "",
      issuerDid: String? = "issuer",
      batches: [BatchEntity] = [BatchEntity.Mock.create()],
      activities: [CredentialActivityEntity] = []) throws
      -> CredentialEntity
    {
      let entity = CredentialEntity()
      entity.id = id
      entity.issuerUrl = issuerUrl
      entity.issuerDid = issuerDid
      entity.batches.append(objectsIn: batches)

      let activityList = List<CredentialActivityEntity>()
      activityList.append(objectsIn: activities)
      entity.activities = activityList

      try Realm.save(entity)
      return entity
    }
  }
}
#endif
