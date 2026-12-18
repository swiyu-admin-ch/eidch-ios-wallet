import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITVault

@Suite(.container)
struct KeyBindingGeneratorTests {

  // MARK: Lifecycle

  init() {
    generator = KeyBindingGenerator()
  }

  // MARK: Internal

  @Test
  func generate_withSoftwareKeyPair_returnsSoftwareKeyBinding() {
    let keyPair = VaultKeyPair.Mock.ES256SavePermanently(id: mockId)

    let keyBinding = generator.generate(from: keyPair)

    #expect(keyBinding == KeyBinding(id: mockId, algorithm: keyPair.algorithm.rawValue, bindingType: .software))
  }

  @Test
  func generate_withHardwareKeyPair_returnsHardwareKeyBinding() {
    let keyPair = VaultKeyPair.Mock.ES256SecureEnclavePermanently(id: mockId)

    let keyBinding = generator.generate(from: keyPair)

    #expect(keyBinding == KeyBinding(id: mockId, algorithm: keyPair.algorithm.rawValue, bindingType: .hardware))
  }

  // MARK: Private

  private let generator: KeyBindingGenerator
  private let mockId = UUID()
}
