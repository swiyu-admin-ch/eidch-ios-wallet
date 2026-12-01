import BITAppAttestation
import BITCore
import BITJWT
import BITSwiyuSharedKMP
import FactoryKit
import Foundation
import Spyable

// MARK: - AuthorizationRequestValidationError

enum AuthorizationRequestValidationError: String, AppError {
  case transactionDataNotSupported = "OV000"
  case verifierAttestationNotSupported = "OV001"
  case decentralizedIdentifierNotSupported = "OV002"
  case invalidJWSSignatureAlgorithm = "OV300"
  case invalidClientId = "OV400"
  case invalidAudience = "OV401"
  case invalidResponseType = "OV402"
  case invalidNonce = "OV403"
  case unknownRegistry = "OV404"
  case invalidVerifierAttestation = "OV405"
  case invalidState = "OV406"
  case verifierAttestationDidNotTrusted = "OV407"

  // MARK: Internal

  var failureReason: String? {
    switch self {
    case .invalidJWSSignatureAlgorithm: "Presentation authorization request JWT has invalid algorithm"
    case .invalidClientId: "Presentation authorization request client identifier is not matching DID in JWT kid header parameter"
    case .invalidAudience: "Presentation authorization request has an invalid audience"
    case .invalidResponseType: "Presentation authorization request has invalid response type"
    case .invalidNonce: "Presentation authorization request has invalid nonce"
    case .unknownRegistry: "Actor DID in presentation authorization request is from unknown registry"
    case .invalidVerifierAttestation: "Verifier attestation of presentation authorization request did not pass validation"
    case .transactionDataNotSupported: "Transaction data is currently not supported in presentation authorization request"
    case .invalidState: "Presentation authorization request has an invalid 'state' parameter"
    case .verifierAttestationNotSupported: "Verifier attestation is not supported for remote presentation authorization requests"
    case .verifierAttestationDidNotTrusted: "DID of verifier attestation is not trusted"
    case .decentralizedIdentifierNotSupported: "DIDs are not supported for proximity presentation authorization requests"
    }
  }
}

// MARK: - AuthorizationRequestValidatorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AuthorizationRequestValidatorProtocol: Sendable {
  func validate(_ jws: AuthorizationRequestJWS, transport: PresentationTransport) async throws
}

// MARK: - AuthorizationRequestValidator

struct AuthorizationRequestValidator: AuthorizationRequestValidatorProtocol {

  // MARK: Internal

  func validate(_ jws: AuthorizationRequestJWS, transport: PresentationTransport) async throws {
    guard jws.header.algorithm == JWTAlgorithm.ES256 else {
      throw AuthorizationRequestValidationError.invalidJWSSignatureAlgorithm
    }

    let clientIdentifier = jws.payload.clientIdentifier

    switch (clientIdentifier.prefix, transport) {
    case (.decentralizedIdentifier, .network):
      try await verifyWithDid(jws, clientIdentifier: clientIdentifier)
    case (.decentralizedIdentifier, .proximity):
      throw AuthorizationRequestValidationError.decentralizedIdentifierNotSupported
    case (.verifierAttestation, .proximity):
      try await verifyWithAttestation(jws, clientIdentifier: clientIdentifier)
    case (.verifierAttestation, .network):
      throw AuthorizationRequestValidationError.verifierAttestationNotSupported
    }

    try validateAudience(jws)
    try jws.payload.validate()

    if transport == .network {
      try await validateTrustStatements(jws)
    }
  }

  // MARK: Private

  @Injected(\.jwsValidator) private var jwsValidator
  @Injected(\.jwsSignatureValidator) private var jwsSignatureValidator
  @Injected(\.jwsDecoder) private var jwsDecoder
  @Injected(\.trustStatementValidator) private var trustStatementValidator
  @Injected(\.didResolverHelper) private var didResolverHelper
  @Injected(\.attestationServiceTrustedDids) private var trustedAttestationDids: [String]

  private func verifyWithDid(_ jws: AuthorizationRequestJWS, clientIdentifier: ClientIdentifier)
    async throws
  {
    try await jwsValidator.validate(jws)
    let kidDid = try didResolverHelper.getDid(from: jws.header.keyIdentifier)
    guard clientIdentifier.clientId.normalizedDid() == kidDid else {
      throw AuthorizationRequestValidationError.invalidClientId
    }
    guard TrustEnvironment(did: clientIdentifier.clientId.normalizedDid()) != .external else {
      throw AuthorizationRequestValidationError.unknownRegistry
    }
  }

  private func verifyWithAttestation(_ jws: AuthorizationRequestJWS, clientIdentifier: ClientIdentifier)
    async throws
  {
    guard let rawAttestation = attestationJWT(fromRawJWS: jws.rawJWS) else {
      throw AuthorizationRequestValidationError.invalidVerifierAttestation
    }

    let attestation: VerifierAttestationJWS
    let attestationData = Data(rawAttestation.utf8)
    attestation = try jwsDecoder.decode(VerifierAttestationJWT.self, from: attestationData)

    guard
      attestation.header.type == VerifierAttestationJWT.expectedType,
      attestation.payload.subject == clientIdentifier.clientId.normalizedDid()
    else {
      throw AuthorizationRequestValidationError.invalidVerifierAttestation
    }

    try jwsSignatureValidator.validate(jws, with: attestation.payload.cnf.jwk)

    try await jwsValidator.validate(attestation)

    let attestationIssuerDid = try didResolverHelper.getDid(from: attestation.header.keyIdentifier)

    guard trustedAttestationDids.contains(attestationIssuerDid) else {
      throw AuthorizationRequestValidationError.verifierAttestationDidNotTrusted
    }
  }

  private func validateAudience(_ jws: AuthorizationRequestJWS) throws {
    if jws.payload.audience == nil || jws.payload.audience == "https://self-issued.me/v2" { return }
    guard jws.payload.audience == jws.payload.issuer else {
      throw AuthorizationRequestValidationError.invalidAudience
    }
  }

  private func attestationJWT(fromRawJWS rawJWS: String) -> String? {
    guard
      let headerSegment = rawJWS.split(separator: ".", maxSplits: 1).first,
      let header = String(headerSegment).base64EncodedURLSafe.base64Decoded,
      let json = try? header.toJsonObject() as? [String: Any]
    else {
      return nil
    }
    return json["jwt"] as? String
  }

  private func validateTrustStatements(_ jws: AuthorizationRequestJWS) async throws {
    let did = try didResolverHelper.getDid(from: jws.header.keyIdentifier)
    if let vqPS = jws.payload.verificationQueryPublicStatement {
      try await trustStatementValidator.validate(vqPS, for: did)
    }
  }
}

extension AuthorizationRequest {

  // MARK: Fileprivate

  fileprivate func validate() throws {
    try validateResponseType()
    try validateNonce()
    try validateTransactionDataIsNil()
    try validateState()
  }

  // MARK: Private

  private func validateResponseType() throws {
    guard responseType == "vp_token" else {
      throw AuthorizationRequestValidationError.invalidResponseType
    }
  }

  private func validateNonce() throws {
    guard !nonce.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
      throw AuthorizationRequestValidationError.invalidNonce
    }
  }

  private func validateTransactionDataIsNil() throws {
    guard transactionData == nil else {
      throw AuthorizationRequestValidationError.transactionDataNotSupported
    }
  }

  private func validateState() throws {
    guard !responseMode.isDigitalCredentialsApi else { return }

    guard let credentials = dcqlQuery.credentials else { return }

    let hasQueryWithoutHolderBinding = credentials.contains(where: {
      $0.requireCryptographicHolderBinding == nil
        || $0.requireCryptographicHolderBinding?.boolValue == false
    })

    guard !hasQueryWithoutHolderBinding || state != nil else {
      throw AuthorizationRequestValidationError.invalidState
    }
  }
}
