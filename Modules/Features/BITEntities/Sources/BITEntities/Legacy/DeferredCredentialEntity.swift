import Foundation
import RealmSwift

class DeferredCredentialEntity: Object {

  @Persisted(primaryKey: true) var id: String
  @Persisted var progressState: String
  @Persisted var endpoint: String
  @Persisted var createdAt: Date
  @Persisted var pollingInterval: Int
  @Persisted var polledAt: Date?
  @Persisted var keyBindings = List<CredentialKeyBindingEntity>()
}
