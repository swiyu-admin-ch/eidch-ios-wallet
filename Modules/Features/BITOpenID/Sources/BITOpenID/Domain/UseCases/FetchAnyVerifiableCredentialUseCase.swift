import BITAnyCredentialFormat
import BITAppAttestation
import BITAppAuth
import BITCore
import BITJWT
import BITNetworking
import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - FetchAnyVerifiableCredentialError

public enum FetchAnyVerifiableCredentialError: String, AppError {
  case credentialEndpointCreationError = "FA300"
  case unknownIssuer = "FA400"
  case expiredInvitation = "FA401"
  case validationFailed = "FA402"
  case invalidVcSchema = "FA403"

  // MARK: Public

  public var failureReason: String? {
    switch self {
    case .credentialEndpointCreationError: "Credential issuer metadata has an invalid credential endpoint"
    case .unknownIssuer: "Issuer is unknown to the trust registries"
    case .expiredInvitation: "Credential offer has expired"
    case .validationFailed: "Credential did not pass validation"
    case .invalidVcSchema: "Credential did not pass JSON schema validation"
    }
  }
}

// MARK: - FetchAnyVerifiableCredentialUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol FetchAnyVerifiableCredentialUseCaseProtocol: Sendable {
  func callAsFunction(
    from offer: CredentialOffer,
    metadataWrapper: CredentialIssuerMetadataWrapper,
    holderBindings: [HolderBinding]?,
    transactionCode: String?) async throws
    -> FetchAnyCredentialResult
}

// MARK: - FetchAnyVerifiableCredentialUseCase

struct FetchAnyVerifiableCredentialUseCase: FetchAnyVerifiableCredentialUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(
    from offer: CredentialOffer,
    metadataWrapper: CredentialIssuerMetadataWrapper,
    holderBindings: [HolderBinding]?,
    transactionCode: String?) async throws
    -> FetchAnyCredentialResult
  {
    let credentialEndpoint = try getCredentialEndpoint(from: metadataWrapper)
    let configuration = try await repository.fetchOpenIdConfiguration(from: offer.issuer)
    let issuanceDPoPKeyPair = try createIssuanceDPoPKeyPair(
      from: configuration,
      holderBindings: holderBindings)

    do {
      let firstHolderBinding = holderBindings?.first
      let tokenRequestDPoPNonce = try await fetchTokenRequestDPoPNonceIfNeeded(
        from: metadataWrapper,
        dpopKeyPair: issuanceDPoPKeyPair)
      let tokenRequestDPoPKeyAttestationJWS = try await fetchDPoPKeyAttestationIfNeeded(
        for: issuanceDPoPKeyPair)
      let authorization = try await fetchAccessToken(
        tokenEndpoint: configuration.tokenEndpoint,
        credentialOffer: offer,
        transactionCode: transactionCode,
        dpopKeyPair: issuanceDPoPKeyPair,
        dpopNonce: tokenRequestDPoPNonce,
        dpopKeyAttestationJWS: tokenRequestDPoPKeyAttestationJWS)
      let credentialRequestNonce = try await fetchCredentialRequestNonceIfNeeded(
        from: metadataWrapper,
        holderBinding: firstHolderBinding,
        dpopKeyPair: issuanceDPoPKeyPair)

      let credentialEncryptionContext = try credentialEncryptionContextGenerator(for: metadataWrapper.credentialIssuerMetadata)

      let context = FetchCredentialContext(
        credentialConfigurationId: metadataWrapper.credentialConfigurationId,
        format: metadataWrapper.selectedCredential.format,
        selectedCredential: metadataWrapper.selectedCredential,
        credentialIssuer: metadataWrapper.credentialIssuerMetadata.credentialIssuer,
        holderBindings: holderBindings,
        authorization: IssuanceAuthorization(
          accessToken: authorization.accessToken,
          dpopKeyPair: authorization.dpopKeyPair,
          resourceServerDPoPNonce: credentialRequestNonce?.dpopNonce),
        nonce: credentialRequestNonce?.nonce,
        credentialEndpoint: credentialEndpoint,
        credentialEncryptionContext: credentialEncryptionContext,
        deferredCredentialEndpoint: metadataWrapper.credentialIssuerMetadata.deferredCredentialEndpoint)

      guard let dispatcherFormat = dispatcher[context.format] else {
        throw CredentialFormatError.formatNotSupported
      }

      let credentials = try await dispatcherFormat.execute(for: context)
      return FetchAnyCredentialResult(
        credentials: credentials,
        authorization: authorization)
    } catch {
      if let issuanceDPoPKeyPair {
        try? issuanceDPoPKeyRepository.delete(issuanceDPoPKeyPair)
      }
      throw error
    }
  }

  // MARK: Private

  @Injected(\.openID4VCIRepository) private var repository: OpenID4VCIRepositoryProtocol
  @Injected(\.anyFetchCredentialDispatcher) private var dispatcher: [CredentialFormat: FetchAnyCredentialUseCaseProtocol]
  @Injected(\.credentialEncryptionContextGenerator) private var credentialEncryptionContextGenerator: CredentialEncryptionContextGeneratorProtocol
  @Injected(\.issuanceDPoPKeyRepository) private var issuanceDPoPKeyRepository: IssuanceDPoPKeyRepositoryProtocol
  @Injected(\.attestationServiceRepository) private var attestationServiceRepository: AttestationServiceRepositoryProtocol
  @Injected(\.clientAttestationRepository) private var clientAttestationRepository: ClientAttestationRepositoryProtocol
  @Injected(\.keyAttestationValidator) private var keyAttestationValidator: KeyAttestationValidatorProtocol
  @Injected(\.userSession) private var userSession: Session
  @Injected(\.supportedDPoPSigningAlgorithms) private var supportedDPoPSigningAlgorithms: [JWTAlgorithm]

  private func getCredentialEndpoint(from metadata: CredentialIssuerMetadataWrapper) throws -> URL {
    guard
      let credentialEndpoint = URL(string: metadata.credentialIssuerMetadata.credentialEndpoint),
      credentialEndpoint.isValidHttpUrl
    else {
      throw FetchAnyVerifiableCredentialError.credentialEndpointCreationError
    }

    return credentialEndpoint
  }

  private func fetchAccessToken(
    tokenEndpoint: URL,
    credentialOffer: CredentialOffer,
    transactionCode: String?,
    dpopKeyPair: VaultKeyPair?,
    dpopNonce: String?,
    dpopKeyAttestationJWS: String?) async throws
    -> IssuanceAuthorization
  {
    do {
      return try await repository.fetchAccessToken(
        from: tokenEndpoint,
        preAuthorizedCode: credentialOffer.preAuthorizedCode,
        transactionCode: transactionCode,
        dpopKeyPair: dpopKeyPair,
        dpopNonce: dpopNonce,
        dpopKeyAttestationJWS: dpopKeyAttestationJWS)
    } catch {
      if let err = error as? NetworkError, err.status == .invalidGrant {
        throw FetchAnyVerifiableCredentialError.expiredInvitation
      }
      if case .invalidGrant = error as? OpenID4VCIRepositoryError {
        throw FetchAnyVerifiableCredentialError.expiredInvitation
      }
      throw error
    }
  }

  private func createIssuanceDPoPKeyPair(
    from configuration: OpenIdConfiguration,
    holderBindings: [HolderBinding]?) throws
    -> VaultKeyPair?
  {
    let supportedAlgorithms = supportedDPoPSigningAlgorithms.map(\.rawValue)
    guard configuration.supportsDPoP(for: supportedAlgorithms) else {
      return nil
    }

    let isHardwareBound = holderBindings?.contains(where: { $0.keyPair.options?.contains(.secureEnclave) == true }) ?? false
    return try issuanceDPoPKeyRepository.create(isHardwareBound: isHardwareBound)
  }

  private func fetchTokenRequestDPoPNonceIfNeeded(
    from metadataWrapper: CredentialIssuerMetadataWrapper,
    dpopKeyPair: VaultKeyPair?) async throws
    -> String?
  {
    guard dpopKeyPair != nil else {
      return nil
    }

    return try? await repository.fetchNonce(from: metadataWrapper.credentialIssuerMetadata.nonceEndpoint).dpopNonce
  }

  private func fetchDPoPKeyAttestationIfNeeded(for keyPair: VaultKeyPair?) async throws -> String? {
    guard let keyPair, keyPair.options?.contains(.secureEnclave) == true else {
      return nil
    }

    guard let context = userSession.context else {
      throw UserSessionError.notLoggedIn
    }

    let clientAttestation = try await clientAttestationRepository.get(using: context)
    let requestBody = try KeyAttestationRequestBody(keyPair: keyPair)
    let keyAttestation = try await attestationServiceRepository.fetchKeyAttestation(
      body: requestBody,
      clientAttestation: clientAttestation)

    guard await keyAttestationValidator(keyPair: keyPair, with: keyAttestation) else {
      throw AttestationServiceRepositoryError.invalidKeyAttestation
    }

    return keyAttestation.rawJWS
  }

  private func fetchCredentialRequestNonceIfNeeded(
    from metadataWrapper: CredentialIssuerMetadataWrapper,
    holderBinding: HolderBinding?,
    dpopKeyPair: VaultKeyPair?) async throws
    -> (nonce: Nonce, dpopNonce: String?)?
  {
    // https://openid.net/specs/openid-4-verifiable-credential-issuance-1_0.html#section-7
    guard holderBinding != nil || dpopKeyPair != nil else {
      return nil
    }

    return try await repository.fetchNonce(from: metadataWrapper.credentialIssuerMetadata.nonceEndpoint)
  }
}
