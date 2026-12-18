import BITAnalytics
import BITAnyCredentialFormat
import BITCore
import BITCredentialShared
import BITJWT
import BITOpenID
import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - RefreshVerifiableCredentialUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol RefreshVerifiableCredentialUseCaseProtocol: Sendable {
  func callAsFunction(_ credential: VerifiableCredential, userInitiated: Bool) async throws -> VerifiableCredential
  func callAsFunction(credentialId: UUID) async throws -> VerifiableCredential
}

extension RefreshVerifiableCredentialUseCaseProtocol {
  func callAsFunction(_ credential: VerifiableCredential) async throws -> VerifiableCredential {
    try await callAsFunction(credential, userInitiated: true)
  }
}

// MARK: - RefreshVerifiableCredentialUseCase

struct RefreshVerifiableCredentialUseCase: RefreshVerifiableCredentialUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(_ credential: VerifiableCredential, userInitiated: Bool) async throws -> VerifiableCredential {
    guard await canBeRefreshed(credential) else { return credential }
    do {
      let metadataJws = try await fetchMetadataUseCase(for: credential.issuerUrl)

      let metadataWrapper = try createMetadataWrapper(for: credential, metadataJws: metadataJws)
      guard !metadataWrapper.selectedCredential.credentialRefreshDisabled else {
        return credential
      }

      let holderBindings = try await holderBindingsGenerator(
        batchSize: metadataWrapper.credentialIssuerMetadata.batchCredentialIssuance?.batchSize,
        proofTypes: metadataWrapper.selectedCredential.proofTypesSupported)
      return try await refresh(
        credential,
        metadataWrapper: metadataWrapper,
        holderBindings: holderBindings,
        userInitiated: userInitiated)
    } catch {
      try await credentialRepository.recordRefreshAttempt(credentialId: credential.id, at: Container.shared.currentDate())
      throw error
    }
  }

  func callAsFunction(credentialId: UUID) async throws -> VerifiableCredential {
    guard let credential = try await credentialRepository.get(id: credentialId) as? VerifiableCredential else {
      throw CredentialRepositoryError.unsupportedCredential
    }
    return try await callAsFunction(credential)
  }

  // MARK: Private

  @Injected(\.checkAndUpdateCredentialStatusUseCase) private var checkAndUpdateCredentialStatusUseCase
  @Injected(\.credentialStatusValidator) private var credentialStatusValidator
  @Injected(\.credentialKeyRepository) private var credentialKeyRepository
  @Injected(\.credentialGenerator) private var credentialGenerator
  @Injected(\.credentialRepository) private var credentialRepository
  @Injected(\.fetchVcMetadataUseCase) private var fetchVcMetadataUseCase
  @Injected(\.holderBindingsGenerator) private var holderBindingsGenerator
  @Injected(\.keyBindingGenerator) private var keyBindingGenerator
  @Injected(\.keyManager) private var keyManager
  @Injected(\.mapCredentialsToKeyBindingsUseCase) private var mapCredentialsToKeyBindingsUseCase
  @Injected(\.fetchMetadataUseCase) private var fetchMetadataUseCase
  @Injected(\.actorIdentityValidator) private var actorIdentityValidator
  @Injected(\.protectedIssuanceValidator) private var protectedIssuanceValidator
  @Injected(\.refreshAnyVerifiableCredentialUseCase) private var refreshAnyVerifiableCredentialUseCase
  @Injected(\.analytics) private var analytics
  @Injected(\.swissProfileStatusEvaluator) private var swissProfileStatusEvaluator

  private func canBeRefreshed(_ credential: VerifiableCredential) async -> Bool {
    guard
      credential.progressionState == .accepted,
      credential.authentication.refreshToken != nil
    else { return false }
    // Revoked credentials will never recover thus check it here. If check fails, assume it's not revoked.
    return (try? await credentialStatusValidator(credential))?.values.contains { $0 != .revoked } ?? true
  }

  private func refresh(
    _ credential: VerifiableCredential,
    metadataWrapper: CredentialIssuerMetadataWrapper,
    holderBindings: [HolderBinding],
    userInitiated: Bool) async throws
    -> VerifiableCredential
  {
    do {
      let dpopKeyPair = try resolveDPoPKeyPair(for: credential)
      let authorization = IssuanceAuthorization(
        accessToken: AccessToken(
          accessToken: credential.authentication.accessToken,
          tokenType: credential.authentication.tokenType,
          refreshToken: credential.authentication.refreshToken),
        dpopKeyPair: dpopKeyPair)
      let result = try await refreshAnyVerifiableCredentialUseCase(
        metadataWrapper: metadataWrapper,
        holderBindings: holderBindings,
        authorization: authorization)
      let authentication = CredentialAuthentication(result.authorization, dpopBinding: result.authorization.dpopKeyPair.map { keyBindingGenerator.generate(from: $0) })

      switch result.credentials {
      case .credential(let credentials):
        let credentialsWithKeyBindings = try mapBatchCredentialsToKeyBindings(
          credentials,
          holderBindings: holderBindings)
        return try await refreshCredential(
          from: credentialsWithKeyBindings,
          currentCredential: credential,
          metadataWrapper: metadataWrapper,
          authentication: authentication,
          userInitiated: userInitiated)

      case .deferred:
        throw RefreshVerifiableCredentialUseCaseError.deferredCredentialResponseNotSupported
      }
    } catch {
      deleteHolderBindings(holderBindings)
      throw error
    }
  }

  private func createMetadataWrapper(
    for credential: VerifiableCredential,
    metadataJws: JWS<CredentialIssuerMetadataJWT>) throws
    -> CredentialIssuerMetadataWrapper
  {
    guard let selectedConfigurationId = credential.selectedConfigurationId else {
      throw RefreshVerifiableCredentialUseCaseError.invalidConfigurationId
    }
    return try CredentialIssuerMetadataWrapper(credentialConfigurationId: selectedConfigurationId, metadataJws: metadataJws)
  }

  private func refreshCredential(
    from credentialsWithKeyBindings: [CredentialWithKeyBinding],
    currentCredential: VerifiableCredential,
    metadataWrapper: CredentialIssuerMetadataWrapper,
    authentication: CredentialAuthentication,
    userInitiated: Bool) async throws
    -> VerifiableCredential
  {
    guard let firstCredentialWithKeyBinding = credentialsWithKeyBindings.first else {
      throw RefreshVerifiableCredentialUseCaseError.invalidCredentialBinding
    }
    try actorIdentityValidator.validate(
      issuerDid: firstCredentialWithKeyBinding.credential.issuer,
      metadataJws: metadataWrapper.metadataJws)

    let anyCredential = firstCredentialWithKeyBinding.credential
    guard await hasSameOrNewerProfileStatus(oldCredential: currentCredential, newCredential: anyCredential) else {
      throw RefreshVerifiableCredentialUseCaseError.invalidSwissProfileStatus
    }
    try await protectedIssuanceValidator(issuerDid: anyCredential.issuer, vcSchemaId: anyCredential.vcSchemaId, metadataWrapper: metadataWrapper)
    let (rawVcSchema, rawOcaBundle) = try await fetchVcMetadataUseCase.execute(anyCredential: anyCredential)

    let generatedCredential = try await credentialGenerator.generate(
      for: credentialsWithKeyBindings,
      rawOcaBundle: rawOcaBundle,
      rawVcSchema: rawVcSchema,
      metadataWrapper: metadataWrapper,
      authentication: authentication)

    let date = Container.shared.currentDate()
    let updatedCredential = VerifiableCredential(
      id: currentCredential.id,
      createdAt: currentCredential.createdAt,
      refreshedAt: userInitiated ? date : currentCredential.refreshedAt,
      lastRefreshAttemptAt: date,
      progressionState: currentCredential.progressionState,
      bundleItems: generatedCredential.bundleItems,
      nextPresentableBundleItemId: generatedCredential.nextPresentableBundleItemId,
      clusters: generatedCredential.clusters,
      format: generatedCredential.format,
      issuerUrl: generatedCredential.issuerUrl,
      selectedConfigurationId: generatedCredential.selectedConfigurationId,
      issuer: generatedCredential.issuer,
      batchData: generatedCredential.batchData,
      authentication: authentication,
      issuerDisplays: generatedCredential.issuerDisplays,
      displays: generatedCredential.displays,
      validFrom: generatedCredential.validFrom,
      validUntil: generatedCredential.validUntil,
      media: generatedCredential.media)

    let savedCredential = try await credentialRepository.applyRefresh(updatedCredential)
    return (try? await checkAndUpdateCredentialStatusUseCase(for: savedCredential)) ?? savedCredential
  }

  private func hasSameOrNewerProfileStatus(oldCredential: VerifiableCredential, newCredential: AnyCredential) async -> Bool {
    guard let oldStatus = await swissProfileStatusEvaluator(oldCredential) else { return true }
    guard let newStatus = await swissProfileStatusEvaluator(anyCredential: newCredential) else { return false }
    return oldStatus <= newStatus
  }

  private func mapBatchCredentialsToKeyBindings(
    _ credentials: [AnyCredential],
    holderBindings: [HolderBinding]) throws
    -> [CredentialWithKeyBinding]
  {
    guard !holderBindings.isEmpty else {
      throw RefreshVerifiableCredentialUseCaseError.invalidCredentialBinding
    }

    return try mapCredentialsToKeyBindingsUseCase(
      credentials: credentials,
      keyPairs: holderBindings.map(\.keyPair))
  }

  private func deleteHolderBindings(_ holderBindings: [HolderBinding]) {
    for holderBinding in holderBindings {
      do {
        try credentialKeyRepository.delete(holderBinding.keyPair)
      } catch {
        analytics.log(errorEvent: AnalyticsErrorEvent.couldNotDeleteHolderBindings(error: error))
      }
    }
  }

  private func resolveDPoPKeyPair(for credential: VerifiableCredential) throws -> VaultKeyPair? {
    guard let dpopBinding = credential.authentication.dpopBinding else {
      return nil
    }

    let algorithm = try VaultAlgorithm(fromSignatureAlgorithm: dpopBinding.algorithm)
    return try keyManager.getKeyPair(
      withIdentifier: dpopBinding.id.uuidString,
      algorithm: algorithm,
      options: dpopBinding.vaultOptions)
  }
}

// MARK: - RefreshVerifiableCredentialUseCaseError

enum RefreshVerifiableCredentialUseCaseError: String, AppError {
  case invalidCredentialBinding = "RV000"
  case invalidConfigurationId = "RV001"
  case deferredCredentialResponseNotSupported = "RV002"
  case invalidSwissProfileStatus = "RV400"

  var failureReason: String? {
    switch self {
    case .invalidCredentialBinding: "Credential could not be mapped to key binding"
    case .invalidConfigurationId: "Credential does not have any configuration id saved"
    case .deferredCredentialResponseNotSupported: "Received deferred credential during refresh"
    case .invalidSwissProfileStatus: "Swiss profile status of new credential is invalid"
    }
  }
}

// MARK: - RefreshVerifiableCredentialUseCase.AnalyticsErrorEvent

extension RefreshVerifiableCredentialUseCase {
  enum AnalyticsErrorEvent: AnalyticsErrorEventProtocol {
    func error() -> any Error {
      switch self {
      case .couldNotDeleteHolderBindings(let error):
        error
      }
    }

    case couldNotDeleteHolderBindings(error: Error)
  }
}
