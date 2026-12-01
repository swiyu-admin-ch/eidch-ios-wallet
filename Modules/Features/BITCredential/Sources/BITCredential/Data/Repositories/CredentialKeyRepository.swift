import BITAppAuth
import BITCore
import BITLocalAuthentication
import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - CredentialKeyRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol CredentialKeyRepositoryProtocol: Sendable {
  func create(algorithm: String, isHardwareBound: Bool) throws -> VaultKeyPair
  func delete(_ keyPair: VaultKeyPair) throws
}

// MARK: - CredentialKeyRepository

struct CredentialKeyRepository: CredentialKeyRepositoryProtocol {

  // MARK: Internal

  enum CredentialKeyRepositoryError: String, AppError {
    case invalidAlgorithm = "CK000"

    var failureReason: String? {
      switch self {
      case .invalidAlgorithm: "Credential uses an unsupported algorithm"
      }
    }
  }

  func create(algorithm: String, isHardwareBound: Bool) throws -> VaultKeyPair {
    guard
      userSession.isLoggedIn,
      let context = userSession.context
    else {
      userSession.endSession()
      throw UserSessionError.notLoggedIn
    }

    let options: VaultOptions = isHardwareBound ? [.secureEnclavePermanently] : [.savePermanently]

    let query = try QueryBuilder()
      .setAccessControlFlags(options.secAccessControl)
      .setProtection(protection)
      .setContext(context)
      .build()

    guard let vaultAlgorithm = VaultAlgorithm(rawValue: algorithm) else {
      throw CredentialKeyRepositoryError.invalidAlgorithm
    }

    return try keyManager.generateKeyPair(
      withIdentifier: UUID().uuidString,
      algorithm: vaultAlgorithm,
      options: options,
      query: query)
  }

  func delete(_ keyPair: VaultKeyPair) throws {
    try keyManager.deleteKeyPair(withIdentifier: keyPair.identifier, algorithm: keyPair.algorithm)
  }

  // MARK: Private

  @Injected(\.keyManager) private var keyManager: KeyManagerProtocol
  @Injected(\.userSession) private var userSession: Session

  private var protection: CFString {
    kSecAttrAccessibleWhenUnlockedThisDeviceOnly
  }

}
