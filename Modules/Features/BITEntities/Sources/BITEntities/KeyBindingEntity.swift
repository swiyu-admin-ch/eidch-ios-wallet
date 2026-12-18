import Foundation
import RealmSwift

public class KeyBindingEntity: Object {

  public enum Algorithm: String, PersistableEnum, Sendable {
    case es256 = "ES256"
    case edDSA = "EdDSA"
  }

  public enum BindingType: String, PersistableEnum, Sendable {
    case software
    case hardware
  }

  @Persisted(primaryKey: true) public var id: UUID
  @Persisted public var algorithm: Algorithm
  @Persisted public var bindingType: BindingType
  @Persisted public var keychainAlias: String
  @Persisted public var createdAt = Date()
}
