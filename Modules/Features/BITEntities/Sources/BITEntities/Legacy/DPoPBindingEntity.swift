import Foundation
import RealmSwift

class DPoPBindingEntity: Object {

  @Persisted(primaryKey: true) var id: UUID
  @Persisted var algorithm: String
  @Persisted var bindingType: String
  @Persisted var publicKey: Data?
  @Persisted var privateKey: Data?
}
