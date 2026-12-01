import BITActivity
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

// MARK: - FetchCredentialUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol FetchCredentialUseCaseProtocol: Sendable {
  /// Legacy entry point kept for eID wallet pairing (PairWalletUseCase), which skips PrepareCredentialIssuanceUseCase
  /// and needs no trust information. Remove once pairing goes through the prepared issuance flow.
  func callAsFunction(from offer: CredentialOffer) async throws -> CredentialProtocol
  func callAsFunction(context: CredentialIssuanceContext, transactionCode: String?) async throws -> CredentialProtocol
}

// MARK: - FetchCredentialUseCase

struct FetchCredentialUseCase: FetchCredentialUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(from offer: CredentialOffer) async throws -> CredentialProtocol {
    let metadataJws = try await fetchMetadataUseCase(for: offer.issuer)
    let metadataWrapper = try CredentialIssuerMetadataWrapper(offer: offer, metadataJws: metadataJws)
    return try await fetchCredential(from: offer, metadataWrapper: metadataWrapper, context: nil, transactionCode: nil)
  }

  func callAsFunction(context: CredentialIssuanceContext, transactionCode: String?) async throws -> CredentialProtocol {
    try await fetchCredential(from: context.offer, metadataWrapper: context.metadataWrapper, context: context, transactionCode: transactionCode)
  }

  // MARK: Private

  @Injected(\.fetchMetadataUseCase) private var fetchMetadataUseCase
  @Injected(\.holderBindingsGenerator) private var holderBindingsGenerator
  @Injected(\.fetchAnyVerifiableCredentialUseCase) private var fetchAnyVerifiableCredentialUseCase
  @Injected(\.credentialKeyRepository) private var credentialKeyRepository
  @Injected(\.analytics) private var analytics: AnalyticsProtocol
  @Injected(\.issuanceDPoPKeyRepository) private var issuanceDPoPKeyRepository
  @Injected(\.fetchVcMetadataUseCase) private var fetchVcMetadataUseCase
  @Injected(\.credentialGenerator) private var credentialGenerator
  @Injected(\.credentialRepository) private var credentialRepository
  @Injected(\.checkAndUpdateCredentialStatusUseCase) private var checkAndUpdateCredentialStatusUseCase
  @Injected(\.activityService) private var activityService
  @Injected(\.mapCredentialsToKeyBindingsUseCase) private var mapCredentialsToKeyBindingsUseCase
  @Injected(\.keyBindingGenerator) private var keyBindingGenerator
  @Injected(\.actorIdentityValidator) private var actorIdentityValidator

  private func fetchCredential(
    from offer: CredentialOffer,
    metadataWrapper: CredentialIssuerMetadataWrapper,
    context: CredentialIssuanceContext?,
    transactionCode: String?) async throws
    -> CredentialProtocol
  {
    let holderBindings = try await holderBindingsGenerator(
      batchSize: metadataWrapper.credentialIssuerMetadata.batchCredentialIssuance?.batchSize,
      proofTypes: metadataWrapper.selectedCredential.proofTypesSupported)
    var issuanceDPoPKeyPair: VaultKeyPair?

    do {
      let result = try await fetchAnyVerifiableCredentialUseCase(
        from: offer,
        metadataWrapper: metadataWrapper,
        holderBindings: holderBindings,
        transactionCode: transactionCode)
      let authorization = result.authorization
      issuanceDPoPKeyPair = authorization.dpopKeyPair

      switch result.credentials {
      case .credential(let credentials):
        if credentials.count > 1 {
          guard metadataWrapper.credentialIssuerMetadata.batchCredentialIssuance?.batchSize != nil else {
            throw FetchCredentialUseCaseError.invalidBatchSize
          }
        }
        let authentication = try createAuthentication(from: authorization)
        return try await generateCredential(
          from: credentials,
          metadata: metadataWrapper,
          authentication: authentication,
          holderBindings: holderBindings,
          context: context)
      case .deferred(let deferredCredentialContext):
        let authentication = try createAuthentication(from: deferredCredentialContext.authorization)
        return try await generateDeferredCredential(
          from: deferredCredentialContext,
          authentication: authentication,
          metadata: metadataWrapper,
          holderBindings: holderBindings)
      }
    } catch {
      if let issuanceDPoPKeyPair {
        try? issuanceDPoPKeyRepository.delete(issuanceDPoPKeyPair)
      }
      let keyPairs = holderBindings.map(\.keyPair)
      do {
        try keyPairs.forEach { try credentialKeyRepository.delete($0) }
      } catch {
        analytics.log(errorEvent: AnalyticsErrorEvent.couldNotDeleteHolderBindings(error: error))
      }
      throw error
    }
  }

  private func generateDeferredCredential(
    from deferredCredentialContext: DeferredCredentialContext,
    authentication: CredentialAuthentication,
    metadata: CredentialIssuerMetadataWrapper,
    holderBindings: [HolderBinding]) async throws
    -> DeferredCredential
  {
    let (rawVcSchema, rawOcaBundle) = try await fetchVcMetadataUseCase.execute(metadata: metadata.selectedCredential)
    let keyBindings = try holderBindings.compactMap { try keyBindingGenerator.generate(from: $0.keyPair) }
    return try await credentialGenerator.generateDeferred(
      deferredCredentialContext,
      keyBindings: keyBindings,
      rawOcaBundle: rawOcaBundle,
      rawVcSchema: rawVcSchema,
      metadataWrapper: metadata,
      authentication: authentication)
  }

  private func generateCredential(
    from credentials: [AnyCredential],
    metadata: CredentialIssuerMetadataWrapper,
    authentication: CredentialAuthentication,
    holderBindings: [HolderBinding],
    context: CredentialIssuanceContext?) async throws
    -> VerifiableCredential
  {
    let credentialsWithKeyBindings = try mapCredentialsToKeyBindingsUseCase(
      credentials: credentials,
      keyPairs: holderBindings.map(\.keyPair))

    guard let firstCredentialWithKeyBinding = credentialsWithKeyBindings.first else {
      throw FetchCredentialUseCaseError.invalidCredentialBinding
    }
    let issuedCredential = firstCredentialWithKeyBinding.credential
    try actorIdentityValidator.validate(
      issuerDid: issuedCredential.issuer,
      metadataJws: metadata.metadataJws)
    let (rawVcSchema, rawOcaBundle) = try await fetchVcMetadataUseCase.execute(anyCredential: issuedCredential)

    let credential = try await credentialGenerator.generate(
      for: credentialsWithKeyBindings,
      rawOcaBundle: rawOcaBundle,
      rawVcSchema: rawVcSchema,
      metadataWrapper: metadata,
      authentication: authentication)

    let savedCredential = try await credentialRepository.create(verifiableCredential: credential)
    return (try? await checkAndUpdateCredentialStatusUseCase(for: savedCredential)) ?? savedCredential
  }

  private func createAuthentication(from authorization: IssuanceAuthorization) throws
    -> CredentialAuthentication
  {
    let dpopBinding = try keyBindingGenerator.generate(from: authorization.dpopKeyPair)

    return CredentialAuthentication(
      accessToken: authorization.accessToken.accessToken,
      tokenType: authorization.accessToken.tokenType,
      refreshToken: authorization.accessToken.refreshToken,
      dpopBinding: dpopBinding)
  }
}

// MARK: - FetchCredentialUseCaseError

public enum FetchCredentialUseCaseError: String, AppError {
  case invalidCredentialBinding = "FC000"
  case invalidBatchSize = "FC300"

  public var failureReason: String? {
    switch self {
    case .invalidCredentialBinding: "Credential could not be mapped to key binding"
    case .invalidBatchSize: "Credential issuer metadata is missing 'batch_size'"
    }
  }
}

// MARK: - FetchCredentialUseCase.AnalyticsErrorEvent

extension FetchCredentialUseCase {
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
