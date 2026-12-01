import BITCore
import BITLocalAuthentication
import BITVault
import FactoryKit
import Foundation
import Security

// MARK: - UniquePassphraseRepository

struct UniquePassphraseRepository: UniquePassphraseRepositoryProtocol {

  // MARK: Internal

  func saveUniquePassphrase(_ data: Data, forAuthMethod authMethod: AuthMethod, inContext context: LAContextProtocol) throws {
    let query = try QueryBuilder()
      .setService(Key.authenticationService)
      .setAccessControlFlags(authMethod.accessControlFlags)
      .setProtection(protection)
      .setContext(context)
      .build()

    try secretManager.set(data, forKey: authMethod.identifierKey, query: query)
  }

  func hasUniquePassphraseSaved(forAuthMethod authMethod: AuthMethod) -> Bool {
    do {
      let query = try QueryBuilder()
        .setService(Key.authenticationService)
        .build()

      return secretManager.exists(key: authMethod.identifierKey, query: query)
    } catch {
      return false
    }
  }

  func getUniquePassphrase(forAuthMethod authMethod: AuthMethod, inContext context: LAContextProtocol) throws -> Data {
    let query = try QueryBuilder()
      .setService(Key.authenticationService)
      .setContext(context)
      .build()

    guard let data = secretManager.data(forKey: authMethod.identifierKey, query: query) else {
      throw UniquePassphraseRepositoryError.missingUniquePassphrase
    }

    return data
  }

  func deleteBiometricUniquePassphrase() throws {
    let query = try QueryBuilder()
      .setService(Key.authenticationService)
      .build()

    try secretManager.removeObject(forKey: AuthMethod.biometric.identifierKey, query: query)
  }

  // MARK: Private

  private enum Key {
    static let authenticationService = "ch.admin.foitt.federal-wallet.authentication"
  }

  @Injected(\.secretManager) private var secretManager: SecretManagerProtocol

  private var protection: CFString {
    kSecAttrAccessibleWhenUnlockedThisDeviceOnly
  }

}

// MARK: - UniquePassphraseRepositoryError

enum UniquePassphraseRepositoryError: String, AppError {
  case missingUniquePassphrase = "UN400"

  var failureReason: String? {
    switch self {
    case .missingUniquePassphrase: "Unique passphrase data is missing, probably entered wrong pin"
    }
  }
}
