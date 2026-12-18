import BITAnyCredentialFormat
import BITCore
import BITCredentialShared
import BITCrypto
import BITOpenID
import BITSdJWT
import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - MapCredentialsToKeyBindingsUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol MapCredentialsToKeyBindingsUseCaseProtocol: Sendable {
  func callAsFunction(credentials: [AnyCredential], keyPairs: [VaultKeyPair]) throws -> [CredentialWithKeyBinding]
  func callAsFunction(credentials: [AnyCredential], keyBindings: [KeyBinding]) throws -> [CredentialWithKeyBinding]
}

// MARK: - CredentialWithKeyBinding

struct CredentialWithKeyBinding {
  let credential: AnyCredential
  let keyBinding: KeyBinding?
}

// MARK: - MapCredentialsToKeyBindingsUseCase

struct MapCredentialsToKeyBindingsUseCase: MapCredentialsToKeyBindingsUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(credentials: [AnyCredential], keyPairs: [VaultKeyPair]) throws -> [CredentialWithKeyBinding] {
    let vcSdJwsCredentials = try makeVcSdJwsCredentials(from: credentials)

    if keyPairs.isEmpty {
      return try makeCredentialsWithoutHolderBindings(vcSdJwsCredentials)
    }

    return try matchKeyBindings(keyPairs, to: vcSdJwsCredentials)
  }

  func callAsFunction(credentials: [AnyCredential], keyBindings: [KeyBinding]) throws -> [CredentialWithKeyBinding] {
    let keyPairs = try makeKeyPairs(from: keyBindings)
    return try callAsFunction(credentials: credentials, keyPairs: keyPairs)
  }

  // MARK: Private

  @Injected(\.keyManager) private var keyManager
  @Injected(\.keyBindingGenerator) private var keyBindingGenerator
  @Injected(\.jwkGenerator) private var jwkGenerator

  private func makeKeyPairs(from keyBindings: [KeyBinding]) throws -> [VaultKeyPair] {
    try keyBindings.map { keyBinding in
      guard let algorithm = VaultAlgorithm(rawValue: keyBinding.algorithm) else {
        throw MapCredentialsToKeyBindingsUseCaseError.invalidKeyBindingAlgorithm
      }

      return try keyManager.getKeyPair(
        withIdentifier: keyBinding.id.uuidString,
        algorithm: algorithm,
        options: keyBinding.vaultOptions)
    }
  }

  private func makeVcSdJwsCredentials(from credentials: [AnyCredential]) throws -> [VcSdJWS] {
    try credentials.map { credential in
      guard let vcSdJwt = credential as? VcSdJWS else {
        throw MapCredentialsToKeyBindingsUseCaseError.invalidCredentialFormat
      }
      return vcSdJwt
    }
  }

  private func makeCredentialsWithoutHolderBindings(_ credentials: [VcSdJWS]) throws -> [CredentialWithKeyBinding] {
    try credentials.map { credential in
      guard credential.payload.keyBinding == nil else {
        throw MapCredentialsToKeyBindingsUseCaseError.noMatchingKeyBinding
      }
      return CredentialWithKeyBinding(credential: credential, keyBinding: nil)
    }
  }

  private func matchKeyBindings(_ keyPairs: [VaultKeyPair], to credentials: [VcSdJWS]) throws -> [CredentialWithKeyBinding] {
    var unmatchedCredentialIndices = Array(credentials.indices)
    var keyBindings = [KeyBinding?](repeating: nil, count: credentials.count)

    for keyPair in keyPairs {
      let keyBinding = keyBindingGenerator.generate(from: keyPair)
      let jwk = try jwkGenerator(from: keyPair)

      guard
        let matchIndex = unmatchedCredentialIndices.firstIndex(where: { credentialIndex in
          credentials[credentialIndex].payload.keyBinding?.jwk == jwk
        })
      else {
        throw MapCredentialsToKeyBindingsUseCaseError.noMatchingKeyBinding
      }

      let matchedCredentialIndex = unmatchedCredentialIndices.remove(at: matchIndex)
      keyBindings[matchedCredentialIndex] = keyBinding
    }

    guard unmatchedCredentialIndices.isEmpty else {
      throw MapCredentialsToKeyBindingsUseCaseError.credentialCountMismatch
    }

    return zip(credentials, keyBindings).map { credential, keyBinding in
      CredentialWithKeyBinding(credential: credential, keyBinding: keyBinding)
    }
  }
}

// MARK: - MapCredentialsToKeyBindingsUseCaseError

enum MapCredentialsToKeyBindingsUseCaseError: String, AppError {
  case invalidCredentialFormat = "MC000"
  case noMatchingKeyBinding = "MC400"
  case invalidKeyBindingAlgorithm = "MC401"
  case credentialCountMismatch = "MC402"

  var failureReason: String? {
    switch self {
    case .invalidCredentialFormat: "Credential format is not supported"
    case .noMatchingKeyBinding: "No matching credential key binding found on credential response"
    case .invalidKeyBindingAlgorithm: "Credential key binding algorithm is not supported"
    case .credentialCountMismatch: "Credential response does not contain one credential per holder binding key"
    }
  }
}
