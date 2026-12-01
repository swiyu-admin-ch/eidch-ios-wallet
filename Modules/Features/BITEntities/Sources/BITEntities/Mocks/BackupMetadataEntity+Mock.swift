#if DEBUG
import BITDataStore
import Foundation
import RealmSwift
@testable import BITCore

extension BackupMetadataEntity: Mockable {
  public struct Mock {
    public static func create(
      id: UUID = UUID(),
      recoveryKey: String? = nil,
      lastCreatedAt: Date? = nil) throws
      -> BackupMetadataEntity
    {
      let entity = BackupMetadataEntity()
      entity.id = id
      entity.recoveryKey = recoveryKey
      entity.lastCreatedAt = lastCreatedAt

      try Realm.save(entity)
      return entity
    }
  }
}
#endif
