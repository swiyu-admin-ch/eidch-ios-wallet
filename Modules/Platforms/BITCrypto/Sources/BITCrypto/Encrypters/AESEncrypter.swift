import BITCore
import CryptoKit
import Foundation
import Spyable

// MARK: - Encryptable

/// A protocol for secure encryption and decryption of data, designed to provide confidentiality through symmetric encryption algorithms.
@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol Encryptable {

  /// Produce a cipher of the data given in parameter.
  /// For an asymmetric key, a derivation must be made considering the algorithm given in parameter.
  /// This is because encryption are working with symmetric keys.
  /// - Parameters:
  ///   - data: The data to to encrypt
  ///   - privateKey: The asymmetricKey to be derived for the encryption
  ///   - length: Length In bytes
  ///   - derivationAlgorithm: The derivation algorithm to be used for the asymmetric key given in parameter
  ///   - initialVector: initialVector to take in consideration for the encryption. Can be nil.
  ///   - Returns: The cipher of the input data
  func encrypt(
    _ data: Data,
    withAsymmetricKey privateKey: SecKey,
    length: Int,
    derivationAlgorithm: SecKeyAlgorithm,
    initialVector: Data?) throws
    -> Data

  /// Produce a cipher of the data given in parameter.
  /// - Parameters:
  ///   - data: The data to to encrypt
  ///   - Returns: The cipher of the input data
  func encrypt(
    _ data: Data,
    withSymmetricKey key: SymmetricKey,
    initialVector: Data?) throws
    -> Data

}

// MARK: - EncrypterError

enum EncrypterError: AppError {
  case cannotRetrievePublicKey
  case cannotCopyKeyExchangeResult(reason: String)
  case cannotSeal

  // MARK: Internal

  var code: String {
    switch self {
    case .cannotRetrievePublicKey: "EC000"
    case .cannotCopyKeyExchangeResult: "EC001"
    case .cannotSeal: "EC002"
    }
  }

  var failureReason: String? {
    switch self {
    case .cannotRetrievePublicKey: "Public key could not be derived from private key"
    case .cannotCopyKeyExchangeResult(reason: let reason): "Derivation of symmetric key failed, reason: \(reason)"
    case .cannotSeal: "Cannot seal data"
    }
  }
}

// MARK: - AESEncrypter

struct AESEncrypter: Encryptable {

  func encrypt(
    _ data: Data,
    withAsymmetricKey privateKey: SecKey,
    length: Int,
    derivationAlgorithm: SecKeyAlgorithm,
    initialVector: Data?) throws
    -> Data
  {
    guard let publicKey = SecKeyCopyPublicKey(privateKey) else {
      throw EncrypterError.cannotRetrievePublicKey
    }
    let derivedKey = try SymmetricKeyUtils.deriveKeyPair(
      from: privateKey,
      and: publicKey,
      using: derivationAlgorithm,
      length: length)

    return try encrypt(data, withSymmetricKey: derivedKey, initialVector: initialVector)
  }

  func encrypt(
    _ data: Data,
    withSymmetricKey key: SymmetricKey,
    initialVector: Data?) throws
    -> Data
  {
    let nonce = Self.createNonce(considering: initialVector)

    guard let encryptedData = try AES.GCM.seal(data, using: key, nonce: nonce).combined else {
      throw EncrypterError.cannotSeal
    }

    return encryptedData
  }
}

extension AESEncrypter {

  private static func createNonce(considering initialVector: Data?) -> AES.GCM.Nonce {
    (try? initialVector.map { try AES.GCM.Nonce(data: $0) }) ?? AES.GCM.Nonce()
  }

}
