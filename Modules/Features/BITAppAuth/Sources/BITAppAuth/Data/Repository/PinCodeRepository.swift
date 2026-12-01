import BITCore
import BITCrypto
import BITVault
import FactoryKit
import Foundation
import Security

// MARK: - PinCodeRepository

struct PinCodeRepository: PinCodeSecretStoreProtocol {

  // MARK: Internal

  @discardableResult
  func createPinCodeSecretMaterial() throws -> PinCodeSecretMaterial {
    let salt = try Data.random(length: appPinSaltLength)
    try setPinSalt(salt)

    let initialVector = try Data.random(length: pepperKeyInitialVectorLength)
    try setPepperInitialVector(initialVector)

    return try PinCodeSecretMaterial(
      salt: salt,
      pepperKey: appPepperKeyRepository.create().privateKey,
      initialVector: initialVector)
  }

  func getPinCodeSecretMaterial() throws -> PinCodeSecretMaterial {
    try PinCodeSecretMaterial(
      salt: getPinSalt(),
      pepperKey: appPepperKeyRepository.get().privateKey,
      initialVector: getPepperInitialVector())
  }

  // MARK: Private

  private enum Key {
    static let authenticationService = "ch.admin.foitt.federal-wallet.authentication"
    static let saltAppPinIdentifier = "saltAppPinIdentifierKey"
    static let pepperInitialVectorIdentifier = "pepperInitialVectorIdentifierKey"
  }

  @Injected(\.secretManager) private var secretManager: SecretManagerProtocol
  @Injected(\.appPepperKeyRepository) private var appPepperKeyRepository: AppPepperKeyRepositoryProtocol
  @Injected(\.appPinSaltLength) private var appPinSaltLength: Int
  @Injected(\.pepperKeyInitialVectorLength) private var pepperKeyInitialVectorLength: Int

  private var protection: CFString {
    kSecAttrAccessibleWhenUnlockedThisDeviceOnly
  }

  private func setPepperInitialVector(_ initialVector: Data) throws {
    let query = try QueryBuilder()
      .setService(Key.authenticationService)
      .setAccessControlFlags([])
      .setProtection(protection)
      .build()

    try secretManager.set(initialVector, forKey: Key.pepperInitialVectorIdentifier, query: query)
  }

  private func getPepperInitialVector() throws -> Data {
    let query = try QueryBuilder()
      .setService(Key.authenticationService)
      .build()

    guard let data = secretManager.data(forKey: Key.pepperInitialVectorIdentifier, query: query) else {
      throw PinCodeRepositoryError.missingPepperInitialVector
    }

    return data
  }

  private func setPinSalt(_ salt: Data) throws {
    let query = try QueryBuilder()
      .setService(Key.authenticationService)
      .setAccessControlFlags([])
      .setProtection(protection)
      .build()

    try secretManager.set(salt, forKey: Key.saltAppPinIdentifier, query: query)
  }

  private func getPinSalt() throws -> Data {
    let query = try QueryBuilder()
      .setService(Key.authenticationService)
      .build()

    guard let data = secretManager.data(forKey: Key.saltAppPinIdentifier, query: query) else {
      throw PinCodeRepositoryError.missingPinSalt
    }

    return data
  }
}

// MARK: - PinCodeRepositoryError

enum PinCodeRepositoryError: String, AppError {
  case missingPepperInitialVector = "AU502"
  case missingPinSalt = "AU503"

  var failureReason: String? {
    switch self {
    case .missingPepperInitialVector: "Pepper initial vector data is missing"
    case .missingPinSalt: "Pin salt data is missing"
    }
  }
}
