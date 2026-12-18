#if DEBUG
import Foundation
import RealmSwift
@testable import BITCore

extension KeyBindingEntity: Mockable {
  public struct Mock {
    public static func create(
      id: UUID = UUID(),
      algorithm: Algorithm = .es256,
      bindingType: BindingType = .hardware,
      keychainAlias: String? = nil)
      -> KeyBindingEntity
    {
      let entity = KeyBindingEntity()
      entity.id = id
      entity.algorithm = algorithm
      entity.bindingType = bindingType
      entity.keychainAlias = keychainAlias ?? id.uuidString
      return entity
    }
  }
}
#endif
