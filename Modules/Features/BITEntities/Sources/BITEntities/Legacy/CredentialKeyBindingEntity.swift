import Foundation
import RealmSwift

class CredentialKeyBindingEntity: Object {

  @Persisted(primaryKey: true) var id: UUID
  @Persisted var algorithm: String
  @Persisted var bindingType: String
  @Persisted var publicKey: Data?
  @Persisted var privateKey: Data?
}
