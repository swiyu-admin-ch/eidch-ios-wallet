import BITCore
import BITEntities
import FactoryKit
import Foundation

extension KeyBindingEntity {

  public convenience init(_ keyBinding: KeyBinding) throws {
    guard let algorithm = Algorithm(caseInsensitiveRawValue: keyBinding.algorithm) else {
      throw KeyBindingEntityError.unsupportedAlgorithm
    }

    self.init()
    id = keyBinding.id
    self.algorithm = algorithm
    bindingType = keyBinding.bindingType == .hardware ? .hardware : .software
    keychainAlias = keyBinding.id.uuidString
    createdAt = Container.shared.currentDate()
  }
}

extension KeyBindingEntity.Algorithm {
  init?(caseInsensitiveRawValue rawValue: String) {
    guard let algorithm = Self.allCases.first(where: { $0.rawValue.uppercased() == rawValue.uppercased() }) else { return nil }
    self = algorithm
  }
}

// MARK: - KeyBindingEntityError

enum KeyBindingEntityError: String, AppError {
  case unsupportedAlgorithm = "KB000"

  var failureReason: String? {
    switch self {
    case .unsupportedAlgorithm: "Key binding algorithm cannot be stored"
    }
  }
}
