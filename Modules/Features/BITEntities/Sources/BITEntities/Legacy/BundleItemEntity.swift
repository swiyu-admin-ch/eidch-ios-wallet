import Foundation
import RealmSwift

class BundleItemEntity: Object {

  @Persisted(primaryKey: true) var id: UUID
  @Persisted var payload: Data
  @Persisted var status: ActivityBundleItemEntity.CredentialStatus
  @Persisted var presented = false
  @Persisted var keyBinding: CredentialKeyBindingEntity?
}
