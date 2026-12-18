import BITCrypto
import BITEntities
import Foundation
import Testing
@testable import BITCredentialShared

struct KeyBindingEntityTests {

  @Test(arguments: [
    (KeyType.software, KeyBindingEntity.BindingType.software),
    (KeyType.hardware, KeyBindingEntity.BindingType.hardware),
  ])
  func init_storesTheIdAsKeychainAlias(keyType: KeyType, bindingType: KeyBindingEntity.BindingType) throws {
    let id = UUID()

    let entity = try KeyBindingEntity(KeyBinding(id: id, algorithm: "ES256", bindingType: keyType))

    #expect(entity.bindingType == bindingType)
    #expect(entity.keychainAlias == id.uuidString)
  }
}
