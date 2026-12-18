import BITEntities
import BITVault
import Foundation

// MARK: - KeychainKey

struct KeychainKey {

  // MARK: Lifecycle

  init?(_ keyBinding: KeyBindingEntity) {
    guard let algorithm = VaultAlgorithm(rawValue: keyBinding.algorithm.rawValue) else { return nil }
    alias = keyBinding.keychainAlias
    self.algorithm = algorithm
  }

  // MARK: Internal

  let alias: String
  let algorithm: VaultAlgorithm
}

extension [KeyBindingEntity] {

  var keychainKeys: [KeychainKey] {
    compactMap(KeychainKey.init)
  }

  var withoutDuplicates: [KeyBindingEntity] {
    var ids = Set<UUID>()
    return filter { ids.insert($0.id).inserted }
  }
}
