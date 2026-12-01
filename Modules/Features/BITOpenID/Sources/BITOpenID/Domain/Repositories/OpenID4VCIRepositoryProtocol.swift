import BITAnyCredentialFormat
import BITCrypto
import BITJWT
import BITNetworking
import BITVault
import Foundation
import Moya
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol OpenID4VCIRepositoryProtocol: Sendable {
  func fetchVcSchemaData(from url: URL) async throws -> VcSchema
  func fetchTypeMetadata(from url: URL) async throws -> (object: TypeMetadata, response: Response)
  func fetchMetadata(from issuerUrl: URL) async throws -> JWS<CredentialIssuerMetadataJWT>
  func fetchOpenIdConfiguration(from issuerURL: URL) async throws -> OpenIdConfiguration
  func fetchIssuerPublicKeyInfo(from jwksUrl: URL) async throws -> PublicKeyInfo
  func fetchAccessToken(
    from url: URL,
    preAuthorizedCode: String,
    transactionCode: String?,
    dpopKeyPair: VaultKeyPair?,
    dpopNonce: String?,
    dpopKeyAttestationJWS: String?) async throws
    -> IssuanceAuthorization
  func refreshAccessToken(
    from url: URL,
    refreshToken: String,
    dpopKeyPair: VaultKeyPair?,
    dpopNonce: String?) async throws
    -> IssuanceAuthorization
  func fetchNonce(from url: URL) async throws -> (nonce: Nonce, dpopNonce: String?)
  func fetchCredential(with context: FetchCredentialContext, credentialRequest: CredentialRequest) async throws -> FetchAnyCredentialResult.Credentials
  func fetchCredential(with context: FetchDeferredCredentialContext, deferredCredentialRequest: DeferredCredentialRequest) async throws -> FetchAnyCredentialResult.Credentials
  func fetchCredentialStatus(from url: URL) async throws -> JWS<TokenStatusList>
}
