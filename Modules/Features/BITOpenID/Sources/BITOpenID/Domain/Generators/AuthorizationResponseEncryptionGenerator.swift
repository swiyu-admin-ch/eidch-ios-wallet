import BITCore
import BITCrypto
import FactoryKit
import Foundation
import Spyable

// MARK: - AuthorizationResponseEncryptionGeneratorError

enum AuthorizationResponseEncryptionGeneratorError: String, AppError {
  case missingClientData = "AR300"
  case noSuitableEncryptionKey = "AR400"
  case unsupportedEncryptionValue = "AR401"

  var failureReason: String? {
    switch self {
    case .missingClientData: "Authorization request is missing client data for encryption"
    case .noSuitableEncryptionKey: "Authorization request has no suitable encryption key for response"
    case .unsupportedEncryptionValue: "Authorization request defines unsupported encryption algorithm"
    }
  }
}

// MARK: - AuthorizationResponseEncryptionGeneratorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AuthorizationResponseEncryptionGeneratorProtocol: Sendable {
  func callAsFunction(for clientMetadata: ClientMetadata?) throws -> AuthorizationResponseEncryption
}

// MARK: - AuthorizationResponseEncryptionGenerator

struct AuthorizationResponseEncryptionGenerator: AuthorizationResponseEncryptionGeneratorProtocol {

  // MARK: Internal

  func callAsFunction(for clientMetadata: ClientMetadata?) throws -> AuthorizationResponseEncryption {
    guard let clientMetadata else { throw AuthorizationResponseEncryptionGeneratorError.missingClientData }
    let algorithms = clientMetadata.encryptedResponseEncValuesSupported?.compactMap { EncryptionAlgorithm(rawValue: $0) }
    guard let algorithm = algorithms?.first else {
      throw AuthorizationResponseEncryptionGeneratorError.unsupportedEncryptionValue
    }

    guard let jwk = clientMetadata.jwks?.keys.first(where: isSupported) else {
      throw AuthorizationResponseEncryptionGeneratorError.noSuitableEncryptionKey
    }
    return AuthorizationResponseEncryption(jwk: jwk, algorithm: algorithm)
  }

  // MARK: Private

  @Injected(\.encryptionSupportedCurves) private var encryptionSupportedCurves

  private func isSupported(_ jwk: JWK) -> Bool {
    guard
      let alg = jwk.alg,
      encryptionSupportedCurves.contains(jwk.crv)
    else {
      return false
    }

    return KeyManagementAlgorithm(rawValue: alg) != nil
  }
}
