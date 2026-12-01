import BITCore
import Foundation
import JWSETKit
import Spyable

// MARK: - JWEEncrypterError

enum JWEEncrypterError: AppError {
  case encrypterCreationFailed
  case encryptionFailed(Error)

  // MARK: Internal

  var code: String {
    switch self {
    case .encrypterCreationFailed: "JE000"
    case .encryptionFailed: "JE001"
    }
  }

  var failureReason: String? {
    switch self {
    case .encrypterCreationFailed: "JWK could not be converted to public key during JWE encryption"
    case .encryptionFailed(let error): "JWE encryption failed, reason: \(error.localizedDescription)"
    }
  }

  static func == (lhs: JWEEncrypterError, rhs: JWEEncrypterError) -> Bool {
    switch (lhs, rhs) {
    case (.encrypterCreationFailed, .encrypterCreationFailed),
         (.encryptionFailed, .encryptionFailed): true
    default: false
    }
  }
}

// MARK: - JWEEncrypterProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol JWEEncrypterProtocol: Sendable {
  func encrypt(data: Data, publicKey: JWK, encryptionAlgorithm: EncryptionAlgorithm, compressionAlgorithm: BITCrypto.CompressionAlgorithm?) throws -> String
}

// MARK: - JWEEncrypter

public struct JWEEncrypter: JWEEncrypterProtocol {

  // MARK: Public

  public func encrypt(
    data: Data,
    publicKey: JWK,
    encryptionAlgorithm: EncryptionAlgorithm,
    compressionAlgorithm: BITCrypto.CompressionAlgorithm?) throws
    -> String
  {
    let keyManagementAlgorithm = try JSONWebKeyEncryptionAlgorithm(from: publicKey)
    let contentEncryptionAlgorithm = try JSONWebContentEncryptionAlgorithm(from: encryptionAlgorithm)
    guard let encryptionKey = try publicKey.jsonWebKey() as? JSONWebECPublicKey else {
      throw JWEEncrypterError.encrypterCreationFailed
    }

    let header = try createHeader(
      publicKey: publicKey,
      compressionAlgorithm: compressionAlgorithm)
    return try withAppError(wrappingAs: JWEEncrypterError.encryptionFailed) {
      let jwe = try JSONWebEncryption(
        protected: header,
        content: data,
        keyEncryptingAlgorithm: keyManagementAlgorithm,
        keyEncryptionKey: encryptionKey,
        contentEncryptionAlgorithm: contentEncryptionAlgorithm)

      return try String(jwe)
    }
  }

  // MARK: Private

  private func createHeader(
    publicKey: JWK,
    compressionAlgorithm: BITCrypto.CompressionAlgorithm?) throws
    -> JOSEHeader
  {
    var header = JOSEHeader()
    header.keyId = publicKey.kid
    header.compressionAlgorithm = compressionAlgorithm.map { JSONWebCompressionAlgorithm(rawValue: $0.rawValue) }

    return header
  }
}
