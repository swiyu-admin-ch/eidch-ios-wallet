import BITCredentialShared
import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - KeyBindingGeneratorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol KeyBindingGeneratorProtocol: Sendable {
  func generate(from keyPair: VaultKeyPair) -> KeyBinding
}

// MARK: - KeyBindingGenerator

struct KeyBindingGenerator: KeyBindingGeneratorProtocol {

  // MARK: Internal

  func generate(from keyPair: VaultKeyPair) -> KeyBinding {
    let isHardwareKey = keyPair.options?.contains(.secureEnclave) ?? false

    return KeyBinding(
      id: UUID(uuidString: keyPair.identifier) ?? UUID(),
      algorithm: keyPair.algorithm.rawValue,
      bindingType: isHardwareKey ? .hardware : .software)
  }
}
