import BITCrypto
import BITEntities
import BITVault
import Foundation

public struct KeyBinding: Codable, Equatable, Swift.Hashable, Sendable {

  // MARK: Lifecycle

  public init(
    id: UUID,
    algorithm: String,
    bindingType: KeyType)
  {
    self.id = id
    self.algorithm = algorithm
    self.bindingType = bindingType
  }

  init(_ entity: KeyBindingEntity) {
    self.init(
      id: entity.id,
      algorithm: entity.algorithm.rawValue,
      bindingType: entity.bindingType == .hardware ? .hardware : .software)
  }

  // MARK: Public

  public let id: UUID
  public let algorithm: String
  public let bindingType: KeyType

  public var vaultOptions: VaultOptions {
    bindingType == .hardware ? .secureEnclave : .none
  }
}
