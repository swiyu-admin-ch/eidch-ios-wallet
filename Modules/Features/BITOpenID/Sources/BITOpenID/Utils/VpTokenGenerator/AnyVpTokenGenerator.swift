import BITAnyCredentialFormat
import BITClaimsPathPointer
import BITCore
import BITVault
import FactoryKit
import Foundation

// MARK: - AnyVpTokenGeneratorError

enum AnyVpTokenGeneratorError: String, AppError {
  case invalidFormat = "TG000"
  case missingDcApiOrigin = "TG300"

  var failureReason: String? {
    switch self {
    case .invalidFormat: "Credential used for creating the VP token has invalid format"
    case .missingDcApiOrigin: "Presentation authorization request has dc_api/dc_api.jwt response mode but no origin"
    }
  }
}

// MARK: - AnyVpTokenGenerator

struct AnyVpTokenGenerator: AnyVpTokenGeneratorProtocol {
  init(anyVpTokenGeneratorDispatcher: [CredentialFormat: AnyVpTokenGeneratorProtocol] = Container.shared.anyVpTokenGeneratorDispatcher()) {
    dispatcher = anyVpTokenGeneratorDispatcher
  }

  func generate(authorizationRequest: AuthorizationRequest, credential: any AnyCredential, keyPair: VaultKeyPair?, paths: [ClaimsPathPointer], withOrigin: String?) throws -> VpToken {
    guard let dispatcherFormat = dispatcher[credential.format] else {
      throw CredentialFormatError.formatNotSupported
    }

    return try dispatcherFormat.generate(authorizationRequest: authorizationRequest, credential: credential, keyPair: keyPair, paths: paths, withOrigin: withOrigin)
  }

  private let dispatcher: [CredentialFormat: AnyVpTokenGeneratorProtocol]
}
