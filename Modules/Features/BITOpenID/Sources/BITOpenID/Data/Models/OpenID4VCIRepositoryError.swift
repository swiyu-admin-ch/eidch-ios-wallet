import BITCore
import Foundation

public enum OpenID4VCIRepositoryError: AppError {
  // OAuth 2.0
  case invalidRequest(String)
  case unauthorizedClient(String)
  case invalidScope(String)
  case invalidClient(String)
  case invalidGrant(String)
  case unsupportedGrantType(String)
  case invalidDPoPProof(String)
  case useDPoPNonce(String, String?)
  case invalidToken(String)
  case insufficientScope(String)
  case expiredAccessToken
  case invalidTransactionCode(String)

  // credential request
  case invalidCredentialRequest(String)
  case unknownCredentialConfiguration(String)
  case unknownCredentialIdentifier(String)
  case invalidProof(String)
  case invalidNonce(String)
  case invalidEncryptionParameters(String)
  case credentialRequestDenied(String)
  case invalidTransactionId(String)

  case unsupportedCredentialStatusCode
  case invalidCredential
  case missingDeferredCredentialEndpoint
  case missingImmediateCredentialData
  case invalidCredentialIssuerMetadataJWT
  case invalidOpenIdConfigurationJWT
  case unencryptedCredentialResponse

  // MARK: Public

  public var code: String {
    switch self {
    case .unknownCredentialConfiguration: "OI000"
    case .unknownCredentialIdentifier: "OI001"
    case .credentialRequestDenied: "OI002"
    case .unsupportedCredentialStatusCode: "OI003"
    case .invalidCredential: "OI004"
    case .missingImmediateCredentialData: "OI300"
    case .invalidRequest: "OI400"
    case .unauthorizedClient: "OI401"
    case .invalidScope: "OI402"
    case .invalidClient: "OI403"
    case .invalidGrant: "OI404"
    case .unsupportedGrantType: "OI405"
    case .invalidDPoPProof: "OI406"
    case .useDPoPNonce: "OI407"
    case .invalidToken: "OI408"
    case .insufficientScope: "OI409"
    case .expiredAccessToken: "OI410"
    case .invalidCredentialRequest: "OI411"
    case .invalidProof: "OI412"
    case .invalidNonce: "OI413"
    case .invalidEncryptionParameters: "OI414"
    case .invalidTransactionId: "OI415"
    case .missingDeferredCredentialEndpoint: "OI416"
    case .invalidCredentialIssuerMetadataJWT: "OI417"
    case .invalidOpenIdConfigurationJWT: "OI418"
    case .unencryptedCredentialResponse: "OI419"
    case .invalidTransactionCode: "OI420"
    }
  }

  public var failureReason: String? {
    switch self {
    case .unknownCredentialConfiguration: "Credential configuration is unknown by issuer"
    case .unknownCredentialIdentifier: "Credential identifier is unknown by issuer"
    case .credentialRequestDenied: "Credential request was denied by issuer"
    case .unsupportedCredentialStatusCode: "Credential response status code is unsupported (should be 200 or 202)"
    case .invalidCredential: "Issued credential is invalid"
    case .missingImmediateCredentialData: "No credential found in credential response"
    case .invalidRequest: "Token request was invalid"
    case .unauthorizedClient: "OAuth client is unauthorized"
    case .invalidScope: "OAuth request has invalid scope"
    case .invalidClient: "OAuth client is invalid"
    case .invalidGrant: "OAuth grant is invalid"
    case .unsupportedGrantType: "OAuth grant type is unsupported"
    case .invalidDPoPProof: "DPoP proof was deemed invalid by issuer"
    case .useDPoPNonce: "Issuer requires a DPoP nonce"
    case .invalidToken: "OAuth access token is invalid/expired"
    case .insufficientScope: "OAuth scope on request is insufficient"
    case .expiredAccessToken: "OAuth access token is expired"
    case .invalidCredentialRequest: "Credential request was deemed invalid by issuer"
    case .invalidProof: "Credential request proof was deemed invalid by issuer"
    case .invalidNonce: "Credential request nonce was deemed invalid by issuer"
    case .invalidEncryptionParameters: "Credential request encryption parameters were deemed invalid by issuer"
    case .invalidTransactionId: "Credential request transaction id was deemed invalid by issuer"
    case .missingDeferredCredentialEndpoint: "Deferred credential endpoint is missing for locally saved deferred credential"
    case .invalidCredentialIssuerMetadataJWT: "Credential issuer metadata JWT did not pass validation"
    case .invalidOpenIdConfigurationJWT: "OpenID configuration JWT did not pass validation"
    case .unencryptedCredentialResponse: "Credential response is unencrypted but encryption is enforced"
    case .invalidTransactionCode: "Invalid transaction code"
    }
  }
}
