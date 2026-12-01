import BITAnyCredentialFormat
import BITAppAuth
import BITClaimsPathPointer
import BITCore
import BITCredential
import BITCredentialShared
import BITCrypto
import BITOpenID
import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - AuthorizationResponseBodyGeneratorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AuthorizationResponseBodyGeneratorProtocol: Sendable {
  func callAsFunction(for compatibleCredential: CompatibleCredential, authorizationRequest: AuthorizationRequest, withOrigin: String?) async throws -> AuthorizationResponse
}

// MARK: - AuthorizationResponseBodyGenerator

struct AuthorizationResponseBodyGenerator: AuthorizationResponseBodyGeneratorProtocol {

  // MARK: Internal

  func callAsFunction(for compatibleCredential: CompatibleCredential, authorizationRequest: AuthorizationRequest, withOrigin: String?) async throws -> AuthorizationResponse {
    guard let queryId = compatibleCredential.dcqlQueryId else {
      throw AuthorizationResponseBodyGeneratorError.missingDcqlQueryId
    }

    let credential = compatibleCredential.credential
    let paths = compatibleCredential.presentingPaths

    let vpToken = try await createVpToken(credential: credential, authorizationRequest: authorizationRequest, paths: paths, withOrigin: withOrigin)

    return AuthorizationResponse(
      vpToken: [queryId: [vpToken]],
      responseMode: authorizationRequest.responseMode,
      state: authorizationRequest.state)
  }

  // MARK: Private

  @Injected(\.keyManager) private var keyManager: KeyManagerProtocol
  @Injected(\.userSession) private var userSession: Session
  @Injected(\.anyVpTokenGenerator) private var anyVpTokenGenerator: AnyVpTokenGeneratorProtocol
  @Injected(\.createAnyCredentialUseCase) private var createAnyCredentialUseCase: CreateAnyCredentialUseCaseProtocol
  @Injected(\.selectCredentialBundleItemUseCase) private var selectCredentialBundleItemUseCase: SelectCredentialBundleItemUseCaseProtocol

  private func createVpToken(credential: VerifiableCredential, authorizationRequest: AuthorizationRequest, paths: [ClaimsPathPointer], withOrigin: String?) async throws -> VpToken {
    guard
      userSession.isLoggedIn,
      let context = userSession.context
    else {
      userSession.endSession()
      throw UserSessionError.notLoggedIn
    }

    let bundleItem = try selectCredentialBundleItemUseCase(credential)

    let anyCredential = try await createAnyCredentialUseCase.execute(from: bundleItem.payload, format: credential.format)
    let query = try QueryBuilder()
      .setContext(context)
      .build()
    var keyPair: VaultKeyPair? = nil
    if
      let keyBinding = bundleItem.keyBinding,
      let vaultAlgorithm = VaultAlgorithm(rawValue: keyBinding.algorithm)
    {
      keyPair = try keyManager.getKeyPair(
        withIdentifier: keyBinding.id.uuidString,
        algorithm: vaultAlgorithm,
        query: query,
        options: keyBinding.vaultOptions)
    }

    return try anyVpTokenGenerator.generate(authorizationRequest: authorizationRequest, credential: anyCredential, keyPair: keyPair, paths: paths, withOrigin: withOrigin)
  }
}

// MARK: - AuthorizationResponseBodyGeneratorError

enum AuthorizationResponseBodyGeneratorError: String, AppError {
  case missingDcqlQueryId = "RB000"

  var failureReason: String? {
    switch self {
    case .missingDcqlQueryId: "Compatible credential does not have a DCQL query ID for creating authorization response"
    }
  }
}
