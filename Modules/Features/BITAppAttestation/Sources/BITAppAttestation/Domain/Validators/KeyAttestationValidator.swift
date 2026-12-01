import BITCore
import BITCrypto
import BITJWT
import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - KeyAttestationValidatorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol KeyAttestationValidatorProtocol: Sendable {
  func callAsFunction(keyPair: VaultKeyPair, with keyAttestation: KeyAttestation) async -> Bool
}

// MARK: - KeyAttestationValidator

struct KeyAttestationValidator: KeyAttestationValidatorProtocol {

  // MARK: Internal

  func callAsFunction(keyPair: VaultKeyPair, with keyAttestation: KeyAttestation) async -> Bool {
    do {
      guard
        supportedSignatureValidationAlgorithms.contains(keyAttestation.header.algorithm),
        let did = try? didResolverHelper.getDid(from: keyAttestation.header.keyIdentifier),
        attestationServiceTrustedDids.contains(did)
      else {
        throw KeyAttestationValidatorError.invalidHeader
      }

      guard
        keyAttestation.payload.expiredAt != nil,
        supportedKeyStorageSecurityLevel.contains(keyAttestation.payload.keyStorage),
        try hasValidAttestedKey(keyPair, keyAttestation.payload.attestedKeys)
      else {
        throw ClientAttestationValidatorError.invalidPayload
      }

      try await jwsValidator.validate(keyAttestation)
      return true
    } catch {
      return false
    }
  }

  // MARK: Private

  @Injected(\.attestationServiceTrustedDids) private var attestationServiceTrustedDids: [String]
  @Injected(\.jwsValidator) private var jwsValidator: JWSValidatorProtocol
  @Injected(\.didResolverHelper) private var didResolverHelper: DidResolverHelperProtocol
  @Injected(\.supportedSignatureValidationAlgorithms) private var supportedSignatureValidationAlgorithms: [JWTAlgorithm]
  @Injected(\.supportedKeyStorageSecurityLevel) private var supportedKeyStorageSecurityLevel: [KeyStorageSecurityLevel]

  private var now: Date {
    Date()
  }

  private func hasValidAttestedKey(_ keyPair: VaultKeyPair, _ jwks: [JWK]) throws -> Bool {
    guard let publicKey = keyPair.publicKey, let jwk = try? JWK(from: publicKey) else {
      throw KeyAttestationValidatorError.invalidPublicKey
    }

    return jwks.contains(jwk)
  }

}

// MARK: - KeyAttestationValidatorError

enum KeyAttestationValidatorError: String, AppError {
  case invalidHeader = "KV400"
  case invalidPayload = "KV401"
  case invalidPublicKey = "KV402"

  var failureReason: String? {
    switch self {
    case .invalidHeader: "Key attestation header has missing or invalid fields"
    case .invalidPayload: "Key attestation payload has missing or invalid fields"
    case .invalidPublicKey: "Key attestation has invalid public key"
    }
  }
}
