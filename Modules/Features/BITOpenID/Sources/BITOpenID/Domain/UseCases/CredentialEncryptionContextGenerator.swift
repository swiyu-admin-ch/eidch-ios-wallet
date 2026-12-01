import BITCore
import BITCrypto
import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - CredentialEncryptionContextGeneratorError

enum CredentialEncryptionContextGeneratorError: String, AppError {
  case noSupportedEncryptionAlgorithm = "CE300"
  case missingIssuerEncryptionKeys = "CE301"
  case noSuitableEncryptionKey = "CE400"

  var failureReason: String? {
    switch self {
    case .noSupportedEncryptionAlgorithm: "Credential issuer metadata has no supported algorithm for encryption (reqest and/or response)"
    case .missingIssuerEncryptionKeys: "Credential issuer metadata has no key for payload encryption"
    case .noSuitableEncryptionKey: "Credential issuer metadata has no suitable key for payload encryption"
    }
  }
}

// MARK: - CredentialEncryptionContextGeneratorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol CredentialEncryptionContextGeneratorProtocol: Sendable {
  func callAsFunction(for metadata: CredentialIssuerMetadata) throws -> CredentialEncryptionContext
}

// MARK: - CredentialEncryptionContextGenerator

struct CredentialEncryptionContextGenerator: CredentialEncryptionContextGeneratorProtocol {

  // MARK: Internal

  func callAsFunction(for metadata: CredentialIssuerMetadata) throws -> CredentialEncryptionContext {
    guard
      let requestEncryptionAlgorithm = metadata.credentialRequestEncryption.supportedEncryptionAlgorithms.first(where: { $0 != .unknown }),
      let responseEncryptionAlgorithm = metadata.credentialResponseEncryption.supportedEncryptionAlgorithms.first(where: { $0 != .unknown })
    else { throw CredentialEncryptionContextGeneratorError.noSupportedEncryptionAlgorithm }

    guard metadata.credentialRequestEncryption.jwks.keys.isEmpty == false else {
      throw CredentialEncryptionContextGeneratorError.missingIssuerEncryptionKeys
    }

    guard let publicKey = metadata.credentialRequestEncryption.jwks.keys.first(where: isSupported) else {
      throw CredentialEncryptionContextGeneratorError.noSuitableEncryptionKey
    }

    return try CredentialEncryptionContext(
      issuerPublicKey: publicKey,
      credentialRequestEncryptionAlgorithm: requestEncryptionAlgorithm,
      credentialRequestEncryptionZipValue: metadata.credentialRequestEncryption.supportedZipValues?.first,
      responseKeyPair: keyRepository.create(using: metadata.credentialResponseEncryption),
      credentialResponseEncryptionAlgorithm: responseEncryptionAlgorithm,
      credentialResponseEncryptionZipValue: metadata.credentialResponseEncryption.supportedZipValues?.first)
  }

  // MARK: Private

  @Injected(\.credentialResponseEncryptionKeyRepository) private var keyRepository
  @Injected(\.encryptionSupportedCurves) private var supportedCurves: [String]

  private func isSupported(_ jwk: JWK) -> Bool {
    guard
      let alg = jwk.alg,
      supportedCurves.contains(jwk.crv)
    else {
      return false
    }

    return KeyManagementAlgorithm(rawValue: alg) != nil
  }
}
