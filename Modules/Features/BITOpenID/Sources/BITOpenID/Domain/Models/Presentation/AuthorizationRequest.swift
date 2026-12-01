import BITCore
import BITCrypto
import BITJWT
import BITSwiyuShared
import Foundation

// MARK: - AuthorizationRequestDecodingError

public enum AuthorizationRequestDecodingError: AppError {
  case invalidQuery
  case invalidPayload(_ underlyingError: Error? = nil)
  case missingDcqlQuery
  case missingVQPS
  case verifiedAndNotVerifiedQueryPresent
  case noQueryFoundOnVQPS

  // MARK: Public

  public var code: String {
    switch self {
    case .invalidQuery: "RO000"
    case .invalidPayload: "RO300"
    case .missingDcqlQuery: "RO301"
    case .missingVQPS: "RO302"
    case .verifiedAndNotVerifiedQueryPresent: "RO303"
    case .noQueryFoundOnVQPS: "RO304"
    }
  }

  public var failureReason: String? {
    switch self {
    case .invalidQuery: "DCQL query does not match any compatible credential"
    case .invalidPayload: "Payload of presentation authorization request is invalid"
    case .missingDcqlQuery: "No DCQL query found on presentation authorization request"
    case .missingVQPS: "Presentation authorization request is missing the VerificationQueryPublicStatement (vqPS)"
    case .verifiedAndNotVerifiedQueryPresent: "Presentation authorization request has verified and non-verified DCQL query"
    case .noQueryFoundOnVQPS: "Presentation authorization request has no DCQL query on VerificationQueryPublicStatement (vqPS)"
    }
  }

  public static func == (lhs: AuthorizationRequestDecodingError, rhs: AuthorizationRequestDecodingError) -> Bool {
    switch (lhs, rhs) {
    case (.invalidPayload, .invalidPayload),
         (.invalidQuery, .invalidQuery),
         (.missingDcqlQuery, .missingDcqlQuery),
         (.missingVQPS, .missingVQPS),
         (.noQueryFoundOnVQPS, .noQueryFoundOnVQPS),
         (.verifiedAndNotVerifiedQueryPresent, .verifiedAndNotVerifiedQueryPresent):
      true
    default:
      false
    }
  }
}

// MARK: - AuthorizationRequest

/// A structure representing OpenID Authorization Request
/// https://openid.net/specs/openid-4-verifiable-presentations-1_0.html#name-authorization-request
public class AuthorizationRequest: Codable {

  // MARK: Lifecycle

  init(
    dcqlQuery: KMP.DcqlQuery,
    state: String? = nil,
    nonce: String,
    responseUri: URL?,
    clientMetadata: ClientMetadata?,
    responseType: String,
    clientId: String,
    responseMode: ResponseMode,
    scope: String?,
    identityTrustStatement: IdentityTrustStatement? = nil,
    verificationQueryPublicStatement: VerificationQueryPublicStatement? = nil,
    protectedVerificationAuthorizationTrustStatement: ProtectedVerificationAuthorizationTrustStatement? = nil,
    transactionData: [String]?,
    expectedOrigins: [String]? = nil) throws
  {
    self.dcqlQuery = dcqlQuery
    self.state = state
    self.nonce = nonce
    self.responseUri = responseUri
    self.clientMetadata = clientMetadata
    self.responseType = responseType
    clientIdentifier = try ClientIdentifier(rawClientId: clientId)
    self.responseMode = responseMode
    self.scope = scope
    self.identityTrustStatement = identityTrustStatement
    self.verificationQueryPublicStatement = verificationQueryPublicStatement
    self.protectedVerificationAuthorizationTrustStatement = protectedVerificationAuthorizationTrustStatement
    self.transactionData = transactionData
    self.expectedOrigins = expectedOrigins
  }

  public required init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)

    state = try container.decodeIfPresent(String.self, forKey: .state)
    nonce = try container.decode(String.self, forKey: .nonce)
    responseUri = try container.decodeIfPresent(URL.self, forKey: .responseUri)
    clientMetadata = try container.decodeIfPresent(ClientMetadata.self, forKey: .clientMetadata)
    responseType = try container.decode(String.self, forKey: .responseType)
    clientIdentifier = try container.decode(ClientIdentifier.self, forKey: .clientId)
    responseMode = try container.decode(ResponseMode.self, forKey: .responseMode)
    scope = try container.decodeIfPresent(String.self, forKey: .scope)
    identityTrustStatement = try container.decodeTrustStatement(IdentityTrustStatementJWT.self)
    protectedVerificationAuthorizationTrustStatement = try container.decodeTrustStatement(ProtectedVerificationAuthorizationTrustStatementJWT.self)
    let (dcqlQuery, vqPS) = try container.getVerifiedQuery(for: scope)
    self.dcqlQuery = dcqlQuery
    verificationQueryPublicStatement = vqPS
    transactionData = try container.decodeIfPresent([String].self, forKey: .transactionData)
    expectedOrigins = try container.decodeIfPresent([String].self, forKey: .expectedOrigins)
  }

  // MARK: Public

  public let state: String?
  public let nonce: String
  public let responseUri: URL?
  public let clientMetadata: ClientMetadata?
  public let clientIdentifier: ClientIdentifier
  public let responseType: String
  public let dcqlQuery: KMP.DcqlQuery
  public let responseMode: ResponseMode
  public let scope: String?
  public let identityTrustStatement: IdentityTrustStatement?
  public let verificationQueryPublicStatement: VerificationQueryPublicStatement?
  public let protectedVerificationAuthorizationTrustStatement: ProtectedVerificationAuthorizationTrustStatement?
  public let transactionData: [String]?
  public let expectedOrigins: [String]?
  public var raw: Data?

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)

    try container.encodeIfPresent(state, forKey: .state)
    try container.encode(nonce, forKey: .nonce)
    try container.encodeIfPresent(responseUri, forKey: .responseUri)
    try container.encodeIfPresent(clientMetadata, forKey: .clientMetadata)
    try container.encode(responseType, forKey: .responseType)
    try container.encode(clientIdentifier, forKey: .clientId)
    try container.encode(responseMode, forKey: .responseMode)
    try container.encodeIfPresent(scope, forKey: .scope)
    try container.encodeIfPresent(transactionData, forKey: .transactionData)
    try container.encodeIfPresent(expectedOrigins, forKey: .expectedOrigins)
  }

  public func isEqual(to other: AuthorizationRequest) -> Bool {
    guard type(of: self) == type(of: other) else { return false }
    return responseMode == other.responseMode &&
      clientIdentifier == other.clientIdentifier &&
      responseType == other.responseType &&
      responseUri == other.responseUri &&
      state == other.state &&
      nonce == other.nonce &&
      clientMetadata == other.clientMetadata &&
      dcqlQuery == other.dcqlQuery &&
      scope == other.scope &&
      identityTrustStatement == other.identityTrustStatement &&
      verificationQueryPublicStatement == other.verificationQueryPublicStatement &&
      protectedVerificationAuthorizationTrustStatement == other.protectedVerificationAuthorizationTrustStatement &&
      transactionData == other.transactionData &&
      expectedOrigins == other.expectedOrigins
  }

  // MARK: Internal

  enum CodingKeys: String, CodingKey {
    case nonce, state
    case responseUri = "response_uri"
    case clientMetadata = "client_metadata"
    case responseType = "response_type"
    case clientId = "client_id"
    case responseMode = "response_mode"
    case scope
    case verifierInfo = "verifier_info"
    case transactionData = "transaction_data"
    case dcqlQuery = "dcql_query"
    case expectedOrigins = "expected_origins"
  }
}

extension KeyedDecodingContainer<AuthorizationRequest.CodingKeys> {
  fileprivate func decodeTrustStatement<T: Decodable, U: JWS<T>>(_ type: T.Type) throws -> U? {
    guard var container = try? nestedUnkeyedContainer(forKey: AuthorizationRequest.CodingKeys.verifierInfo) else {
      return nil
    }

    let decoder = JWSDecoder()
    while !container.isAtEnd {
      let info = try container.decode(AuthorizationRequest.VerifierInfo.self)
      let data = Data(info.data.utf8)
      guard let decoded = try? decoder.decode(T.self, from: data) else { continue }
      return decoded as? U
    }
    return nil
  }

  fileprivate func getVerifiedQuery(for scope: String?) throws -> (KMP.DcqlQuery, VerificationQueryPublicStatement?) {
    let dcqlQuery = try decodeIfPresent(DcqlQuery.self, forKey: .dcqlQuery)?.query
    if let scope {
      guard dcqlQuery == nil else { throw AuthorizationRequestDecodingError.verifiedAndNotVerifiedQueryPresent }
      guard let trustStatement = try decodeTrustStatement(VerificationQueryPublicStatementJWT.self) else { throw AuthorizationRequestDecodingError.missingVQPS }
      let vqPS = trustStatement.payload
      guard vqPS.request.scope == scope else { throw AuthorizationRequestDecodingError.noQueryFoundOnVQPS }
      return (vqPS.request.dcqlQuery.query, trustStatement)
    }
    guard let dcqlQuery else { throw AuthorizationRequestDecodingError.missingDcqlQuery }
    return (dcqlQuery, nil)
  }
}

// MARK: - AuthorizationRequest.ResponseMode

extension AuthorizationRequest {
  public enum ResponseMode: String, Codable, Sendable {
    case directPostJWT = "direct_post.jwt"
    /// Unsigned Digital Credentials API response used by the proximity flow.
    case dcApi = "dc_api"
    /// Kept for the proximity (check app) flow during the migration to ``dcApi``. The OID4VP
    /// response isn't JWE-encrypted for this mode either way, since the BLE proximity transport
    /// already provides end-to-end encryption at the transport level.
    ///
    /// support for the browser with an encrypted container arrives.
    case dcApiJWT = "dc_api.jwt"
  }
}

extension AuthorizationRequest.ResponseMode {
  /// Whether this mode belongs to the Digital Credentials API family (`dc_api` / `dc_api.jwt`),
  /// as opposed to `direct_post.jwt`.
  var isDigitalCredentialsApi: Bool {
    self == .dcApi || self == .dcApiJWT
  }
}

// MARK: - AuthorizationRequest.VerifierInfo

extension AuthorizationRequest {
  public struct VerifierInfo: Codable, Equatable {
    public init(format: Format, data: String) {
      self.format = format
      self.data = data
    }

    public let format: Format
    public let data: String

    public enum Format: String, Codable, Equatable {
      case jwt
    }
  }
}

// MARK: - AuthorizationRequest + Equatable

extension AuthorizationRequest: Equatable {
  public static func == (lhs: AuthorizationRequest, rhs: AuthorizationRequest) -> Bool {
    lhs.isEqual(to: rhs)
  }
}

public typealias Verifier = ClientMetadata

// MARK: - ClientMetadata

/// Implementation of Human-Readable Client Metadata as of
/// https://datatracker.ietf.org/doc/html/rfc7591#section-2.2
public struct ClientMetadata: Codable, Equatable, Changeable {

  // MARK: Lifecycle

  public init(
    clientName: LocalizedDisplay<String>?,
    logoUri: LocalizedDisplay<URL>?,
    jwks: JWKs?,
    encryptedResponseEncValuesSupported: [String]?)
  {
    self.clientName = clientName
    self.logoUri = logoUri
    self.jwks = jwks
    self.encryptedResponseEncValuesSupported = encryptedResponseEncValuesSupported
  }

  public init(from decoder: Decoder) throws {
    let dynamicContainer = try decoder.container(keyedBy: DynamicCodingKey.self)
    clientName = try LocalizedDisplay<String>(from: dynamicContainer, withBaseKey: "client_name")
    logoUri = try LocalizedDisplay<URL>(from: dynamicContainer, withBaseKey: "logo_uri")

    let staticContainer = try decoder.container(keyedBy: CodingKeys.self)
    jwks = try staticContainer.decodeIfPresent(JWKs.self, forKey: .jwks)
    encryptedResponseEncValuesSupported = try staticContainer.decodeIfPresent([String].self, forKey: .encryptedResponseEncValuesSupported)
  }

  // MARK: Public

  public let clientName: LocalizedDisplay<String>?
  public let logoUri: LocalizedDisplay<URL>?
  public var jwks: JWKs?
  public var encryptedResponseEncValuesSupported: [String]?

  // MARK: Private

  private enum CodingKeys: String, CodingKey {
    case jwks
    case encryptedResponseEncValuesSupported = "encrypted_response_enc_values_supported"
  }

}

// MARK: ClientMetadata.JWKs

extension ClientMetadata {
  public struct JWKs: Codable, Equatable, Sendable {
    public let keys: [JWK]

    public init(keys: [JWK]) {
      self.keys = keys
    }
  }
}
