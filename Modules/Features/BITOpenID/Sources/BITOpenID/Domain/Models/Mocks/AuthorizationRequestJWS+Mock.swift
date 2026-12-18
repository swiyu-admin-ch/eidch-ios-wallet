#if DEBUG
import Foundation
@testable import BITCore
@testable import BITJWT

extension AuthorizationRequestJWS: Mockable {
  public struct Mock {

    // MARK: Public

    public static let sampleData = getData(fromFile: "authorization-request-jwt", bundle: Bundle.module) ?? Data()
    public static let missingNonce = getData(fromFile: "authorization-request-jwt-missing-nonce", bundle: Bundle.module) ?? Data()
    public static let sampleWithoutVerifiedQueryData = getData(fromFile: "authorization-request-jwt-without-verified-query", bundle: Bundle.module) ?? Data()
    public static let sampleWithProtectedClaimsData = getData(fromFile: "authorization-request-jwt-with-protected-claims", bundle: Bundle.module) ?? Data()
    public static let missingDcqlQueryAndScopeData = getData(fromFile: "authorization-request-jwt-missing-dcql-query-and-scope", bundle: Bundle.module) ?? Data()
    public static let dcqlQueryAndScopeData = getData(fromFile: "authorization-request-jwt-dcql-query-and-scope", bundle: Bundle.module) ?? Data()
    public static let missingVqPS = getData(fromFile: "authorization-request-jwt-missing-vqps", bundle: Bundle.module) ?? Data()
    public static let queryScopeMismatch = getData(fromFile: "authorization-request-jwt-query-scope-mismatch", bundle: Bundle.module) ?? Data()
    public static let duplicateTrustStatements = getData(fromFile: "authorization-request-jwt-duplicate-trust-statements", bundle: Bundle.module) ?? Data()
    public static let matchingQueryData = getData(fromFile: "authorization-request-jwt-matching-query", bundle: Bundle.module) ?? Data()
    public static let withoutClientMetadataData = getData(fromFile: "authorization-request-jwt-no-client-metadata", bundle: Bundle.module) ?? Data()
    public static let unsupportedClientMetadata = getData(fromFile: "authorization-request-jwt-unsupported-client-metadata", bundle: Bundle.module) ?? Data()
    public static let withConstraintsData = getData(fromFile: "authorization-request-jwt-with-constraints", bundle: Bundle.module) ?? Data()
    public static let clientIdNotADidData = getData(fromFile: "authorization-request-jwt-client-id-not-a-did", bundle: Bundle.module) ?? Data()
    public static let unsupportedClientIdData = getData(fromFile: "authorization-request-jwt-with-unsupported-client-id", bundle: Bundle.module) ?? Data()

    public static let sampleJWT: AuthorizationRequestJWT = decode(
      fromFile: "authorization-request-jwt", dateFormatter: .secondsSince1970, bundle: Bundle.module)

    public static let sample: AuthorizationRequestJWS = createObject(header: jwsHeader)
    /// Proximity request using the deprecated `dc_api.jwt` response mode.
    public static let sampleProximityDcApiJWT: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: proximityDcApiJWTRequest)
    /// Proximity request using the `dc_api` response mode that's replacing ``sampleProximityDcApiJWT``.
    public static let sampleProximityDcApi: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: proximityDcApiRequest)
    public static let sampleWithoutVerifiedQuery: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: sampleWithoutVerifiedQueryPayload)
    public static let identityTrustedWithoutVerifiedQuery: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: identityTrustedWithoutVerifiedQueryPayload)
    public static let sampleWithoutIdentityTrustPayload: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: withoutIdentityTrustPayload)
    public static let sampleWithProtectedClaims: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: sampleWithProtectedClaimsPayload)
    public static let inlineQueryWithMultipleStatements: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: inlineQueryWithMultipleStatementsPayload)
    public static let scopeWithMultipleStatements: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: scopeWithMultipleStatementsPayload)
    public static let multipleVerificationAuthorizations: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: multipleVerificationAuthorizationsPayload)
    public static let clientIdDIDPrefix: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: clientIdDidPrefixPayload)

    public static let verifierAttestationPrefix: AuthorizationRequestJWS = createObject(header: verifierAttestationJwsHeader, payload: proximityDcApiJWTRequest, rawJWS: rawJWSWithAttestationHeader)
    public static let verifierAttestationMissingHeader: AuthorizationRequestJWS = createObject(header: verifierAttestationJwsHeader, payload: proximityDcApiJWTRequest, rawJWS: rawJWSWithoutAttestationHeader)
    public static let kidMismatch: AuthorizationRequestJWS = createObject(header: jwsHeaderDidMismatch, payload: clientIdDidPrefixPayload)
    public static let unsupportedResponseType: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: unsupportedResponseTypePayload)
    public static let transactionData: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: transactionDataPayload)
    public static let missingState: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: missingStatePayload)
    public static let emptyNonce: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: emptyNoncePayload)
    public static let clientIdMismatch: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: clientIdMismatchPayload)
    public static let unsupportedAlgorithm: AuthorizationRequestJWS = createObject(header: JWSHeader(algorithm: JWTAlgorithm.ES384))
    public static let audienceIssuerMismatch: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: audienceIssuerMismatchPayload)
    public static let noAudience: AuthorizationRequestJWS = createObject(header: jwsHeader, payload: noAudiencePayload)

    // MARK: Internal

    static let matchingQuery = loadRequest(fromFile: "authorization-request-jwt-matching-query")
    static let mismatchingStatement = loadRequest(fromFile: "authorization-request-mismatching-statement")
    static let invalidStatement = loadRequest(fromFile: "authorization-request-invalid-statement")
    static let missingStateDcApi = loadRequest(fromFile: "authorization-request-jwt-missing-state-dc-api")

    // MARK: Private

    private static let inlineQueryWithMultipleStatementsPayload: AuthorizationRequestJWT = Mocker.decode(fromFile: "authorization-request-jwt-inline-query-multiple-statements", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let scopeWithMultipleStatementsPayload: AuthorizationRequestJWT = Mocker.decode(fromFile: "authorization-request-jwt-scope-multiple-statements", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let multipleVerificationAuthorizationsPayload: AuthorizationRequestJWT = Mocker.decode(fromFile: "authorization-request-jwt-multiple-verification-authorizations", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let clientIdMismatchPayload: AuthorizationRequestJWT = Mocker.decode(fromFile: "authorization-request-jwt-client-id-mismatch", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let proximityDcApiJWTRequest: AuthorizationRequestJWT = Mocker.decode(fromFile: "authorization-request-dc-api-jwt-proximity", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let proximityDcApiRequest: AuthorizationRequestJWT = Mocker.decode(fromFile: "authorization-request-dc-api-proximity", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let sampleWithoutVerifiedQueryPayload: AuthorizationRequestJWT = Mocker.decode(fromFile: "authorization-request-jwt-without-verified-query", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let identityTrustedWithoutVerifiedQueryPayload: AuthorizationRequestJWT = Mocker.decode(fromFile: "authorization-request-jwt-with-identity-trust-without-verified-query", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let sampleWithProtectedClaimsPayload: AuthorizationRequestJWT = Mocker.decode(fromFile: "authorization-request-jwt-with-protected-claims", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let sampleWithProtectedClaimsWithoutIdentityTrustPayload: AuthorizationRequestJWT = Mocker.decode(fromFile: "authorization-request-jwt-with-protected-claims-without-identity-trust", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let withoutIdentityTrustPayload: AuthorizationRequestJWT = Mocker.decode(fromFile: "authorization-request-jwt-without-identity-trust", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let clientIdDidPrefixPayload: AuthorizationRequestJWT = decode(fromFile: "authorization-request-jwt-did-prefix", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let unsupportedResponseTypePayload: AuthorizationRequestJWT = decode(fromFile: "authorization-request-jwt-unsupported-response-type", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let transactionDataPayload: AuthorizationRequestJWT = decode(fromFile: "authorization-request-jwt-with-transaction-data", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let missingStatePayload: AuthorizationRequestJWT = decode(fromFile: "authorization-request-jwt-missing-state", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let emptyNoncePayload: AuthorizationRequestJWT = decode(fromFile: "authorization-request-jwt-empty-nonce", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let audienceIssuerMismatchPayload: AuthorizationRequestJWT = decode(fromFile: "authorization-request-jwt-audience-mismatch", dateFormatter: .secondsSince1970, bundle: Bundle.module)
    private static let noAudiencePayload: AuthorizationRequestJWT = decode(fromFile: "authorization-request-jwt-no-audience", dateFormatter: .secondsSince1970, bundle: Bundle.module)

    private static let jwsHeader = JWSHeader(
      algorithm: JWTAlgorithm.ES256, type: "oauth-authz-req+jwt",
      keyIdentifier: "did:example:12345#key-1")
    private static let jwsHeaderDidMismatch = JWSHeader(
      algorithm: JWTAlgorithm.ES256, keyIdentifier: "did:example:mismatch#key-1")
    private static let verifierAttestationJwsHeader = JWSHeader(
      algorithm: JWTAlgorithm.ES256,
      type: "oauth-authz-req+jwt",
      keyIdentifier: nil)

    /// Compact JWS whose protected header carries a `jwt` parameter (the verifier attestation JWT).
    private static let rawJWSWithAttestationHeader = compactJWS(
      header: #"{"alg":"ES256","typ":"oauth-authz-req+jwt","jwt":"raw.attestation.jwt"}"#)
    /// Compact JWS whose protected header has no `jwt` parameter.
    private static let rawJWSWithoutAttestationHeader = compactJWS(
      header: #"{"alg":"ES256","typ":"oauth-authz-req+jwt"}"#)

    private static func createObject(
      header: JWSHeader, payload: AuthorizationRequestJWT = sampleJWT, rawJWS: String = "rawJWS")
      -> AuthorizationRequestJWS
    {
      JWS(payload: payload, rawPayload: "{\"iss\":\"issuer\"}", rawJWS: rawJWS, header: header)
    }

    private static func loadRequest(fromFile filename: String) -> AuthorizationRequestJWS {
      let rawPayload = getString(fromFile: filename, ofType: "json", bundle: .module)
      return JWS(
        payload: Mocker.decode(fromData: Data(rawPayload.utf8), dateFormatter: .secondsSince1970),
        rawPayload: rawPayload,
        rawJWS: "rawJWS",
        header: jwsHeader)
    }

    private static func compactJWS(header: String) -> String {
      let encodedHeader = Data(header.utf8).base64EncodedString()
        .replacingOccurrences(of: "=", with: "")
        .replacingOccurrences(of: "+", with: "-")
        .replacingOccurrences(of: "/", with: "_")
      return "\(encodedHeader).payload.signature"
    }
  }
}
#endif
