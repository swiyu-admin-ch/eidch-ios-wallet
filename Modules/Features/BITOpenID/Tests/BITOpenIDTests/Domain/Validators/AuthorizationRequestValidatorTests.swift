// swiftlint:disable implicitly_unwrapped_optional force_try
import BITAppAttestation
import BITCrypto
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITJWT
@testable import BITOpenID
@testable import BITTestingCore

@Suite(.container)
struct AuthorizationRequestValidatorTests {

  // MARK: Lifecycle

  init() {
    let jwsValidatorMock = JWSValidatorMock<AuthorizationRequestJWT>()
    let didResolverSpy = DidResolverHelperProtocolSpy()
    let jwsSignatureValidatorMock = JWSSignatureValidatorProtocolSpy()

    self.jwsValidatorMock = jwsValidatorMock
    self.didResolverSpy = didResolverSpy
    self.jwsSignatureValidatorMock = jwsSignatureValidatorMock

    Container.shared.jwsValidator.register { jwsValidatorMock }
    Container.shared.jwsSignatureValidator.register { jwsSignatureValidatorMock }
    Container.shared.didResolverHelper.register { didResolverSpy }
    Container.shared.trustEnvironmentDidRegex.register { #/^did:example:.*/# }

    validator = AuthorizationRequestValidator()

    createSuccessState()
  }

  // MARK: Internal

  struct ValidationCase {
    let build: @Sendable () -> AuthorizationRequestJWS
    let expected: AuthorizationRequestValidationError
  }

  // MARK: - decentralized_identifier prefix (network)

  @Test(arguments: [
    AuthorizationRequestJWS.Mock.sample,
    AuthorizationRequestJWS.Mock.clientIdDIDPrefix,
    AuthorizationRequestJWS.Mock.noAudience,
    AuthorizationRequestJWS.Mock.sampleWithoutVerifiedQuery,
  ])
  func validate_validCases_validates(jws: AuthorizationRequestJWS) async throws {
    try await validator.validate(jws, transport: .network)

    #expect(jwsValidatorMock.validateDateActivationBufferCallsCount == 1)
    #expect(jwsValidatorMock.validateDateActivationBufferReceivedJws?.rawJWS == jws.rawJWS)
  }

  @Test
  func validate_expired_throwsError() async {
    jwsValidatorMock.validateDateThrowableError = JWSValidatorError.expired

    await #expect(throws: JWSValidatorError.expired) {
      try await validator.validate(AuthorizationRequestJWS.Mock.sample, transport: .network)
    }
  }

  @Test(arguments: [
    ValidationCase(build: { AuthorizationRequestJWS.Mock.unsupportedAlgorithm }, expected: .invalidJWSSignatureAlgorithm),
    ValidationCase(build: { AuthorizationRequestJWS.Mock.clientIdMismatch }, expected: .invalidClientId),
    ValidationCase(build: { AuthorizationRequestJWS.Mock.unsupportedResponseType }, expected: .invalidResponseType),
    ValidationCase(build: { AuthorizationRequestJWS.Mock.transactionData }, expected: .transactionDataNotSupported),
    ValidationCase(build: { AuthorizationRequestJWS.Mock.audienceIssuerMismatch }, expected: .invalidAudience),
  ])
  func validate_knownValidationErrors(testCase: ValidationCase) async {
    let jws = testCase.build()

    await #expect(throws: testCase.expected) {
      try await validator.validate(jws, transport: .network)
    }
  }

  @Test
  func validate_emptyNonce_throwsInvalidNonce() async {
    await #expect(throws: AuthorizationRequestValidationError.invalidNonce) {
      try await validator.validate(AuthorizationRequestJWS.Mock.emptyNonce, transport: .network)
    }
  }

  @Test
  func validate_kidMismatch_throwsInvalidClientId() async {
    didResolverSpy.getDidFromReturnValue = "did:example:mismatch"

    await #expect(throws: AuthorizationRequestValidationError.invalidClientId) {
      try await validator.validate(AuthorizationRequestJWS.Mock.sample, transport: .network)
    }
  }

  @Test
  func validate_kidMismatch_throwsUnknownRegistry() async {
    Container.shared.trustEnvironmentDidRegex.register { #/^did:unknownRegistry:.*/# }

    await #expect(throws: AuthorizationRequestValidationError.unknownRegistry) {
      try await validator.validate(AuthorizationRequestJWS.Mock.sample, transport: .network)
    }
  }

  @Test
  func validate_didResolverThrows_throws() async {
    didResolverSpy.getDidFromThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await validator.validate(AuthorizationRequestJWS.Mock.sample, transport: .network)
    }
  }

  @Test
  func validate_jwsValidatorThrows_rethrowsError() async {
    jwsValidatorMock.validateDateThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await validator.validate(AuthorizationRequestJWS.Mock.sample, transport: .network)
    }
  }

  @Test
  func validate_decentralizedIdentifierOnProximity_throwsNotSupported() async {
    await #expect(throws: AuthorizationRequestValidationError.decentralizedIdentifierNotSupported) {
      try await validator.validate(AuthorizationRequestJWS.Mock.clientIdDIDPrefix, transport: .proximity)
    }
  }

  // MARK: - verifier_attestation prefix (proximity)

  @Test
  func validate_verifierAttestationTrustedIssuer_succeeds() async throws {
    let validator = configureVerifierAttestation()

    try await validator.validate(AuthorizationRequestJWS.Mock.verifierAttestationPrefix, transport: .proximity)

    #expect(jwsSignatureValidatorMock.validateWithCallsCount == 1)
    #expect(jwsSignatureValidatorMock.validateWithReceivedArguments?.rawJWS == AuthorizationRequestJWS.Mock.verifierAttestationPrefix.rawJWS)
    #expect(jwsSignatureValidatorMock.validateWithReceivedArguments?.jwk == attestationBoundJwk)
    #expect(jwsValidatorMock.validateDateActivationBufferCallsCount == 1)
    #expect(jwsValidatorMock.validateActivationBufferCallsCount == 0)
  }

  @Test
  func validate_verifierAttestationUntrustedIssuer_throwsDidNotTrusted() async {
    let validator = configureVerifierAttestation(trustedDids: ["did:example:someoneElse"])

    await #expect(throws: AuthorizationRequestValidationError.verifierAttestationDidNotTrusted) {
      try await validator.validate(AuthorizationRequestJWS.Mock.verifierAttestationPrefix, transport: .proximity)
    }
    // Outer JWS signature is verified using the bound key even before the trust check.
    #expect(jwsSignatureValidatorMock.validateWithCallsCount == 1)
  }

  @Test
  func validate_verifierAttestationMissingHeaderJwt_throwsInvalidVerifierAttestation() async {
    let validator = configureVerifierAttestation()

    await #expect(throws: AuthorizationRequestValidationError.invalidVerifierAttestation) {
      try await validator.validate(AuthorizationRequestJWS.Mock.verifierAttestationMissingHeader, transport: .proximity)
    }
  }

  @Test
  func validate_verifierAttestationSubjectMismatch_throwsInvalidVerifierAttestation() async {
    let validator = configureVerifierAttestation(attestationSubject: "not-the-client-id")

    await #expect(throws: AuthorizationRequestValidationError.invalidVerifierAttestation) {
      try await validator.validate(AuthorizationRequestJWS.Mock.verifierAttestationPrefix, transport: .proximity)
    }
  }

  @Test
  func validate_verifierAttestationWrongType_throwsInvalidVerifierAttestation() async {
    let validator = configureVerifierAttestation(headerType: "something-else+jwt")

    await #expect(throws: AuthorizationRequestValidationError.invalidVerifierAttestation) {
      try await validator.validate(AuthorizationRequestJWS.Mock.verifierAttestationPrefix, transport: .proximity)
    }
  }

  @Test
  func validate_verifierAttestationAuthorizationRequestSignatureInvalid_throwsInvalidVerifierAttestation() async {
    let validator = configureVerifierAttestation()
    jwsSignatureValidatorMock.validateWithThrowableError = JWSSignatureValidatorError.invalidSignature

    await #expect(throws: JWSSignatureValidatorError.invalidSignature) {
      try await validator.validate(AuthorizationRequestJWS.Mock.verifierAttestationPrefix, transport: .proximity)
    }
  }

  @Test
  func validate_verifierAttestationDateValidationThrows_rethrowsError() async {
    let validator = configureVerifierAttestation()
    jwsValidatorMock.validateDateThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await validator.validate(AuthorizationRequestJWS.Mock.verifierAttestationPrefix, transport: .proximity)
    }
  }

  @Test
  func validate_verifierAttestationIssuerDidResolutionFails_throwsDidNotFound() async {
    let validator = configureVerifierAttestation()
    didResolverSpy.getDidFromThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await validator.validate(AuthorizationRequestJWS.Mock.verifierAttestationPrefix, transport: .proximity)
    }
  }

  @Test
  func validate_verifierAttestationOnNetwork_throwsNotSupported() async {
    await #expect(throws: AuthorizationRequestValidationError.verifierAttestationNotSupported) {
      try await validator.validate(AuthorizationRequestJWS.Mock.verifierAttestationPrefix, transport: .network)
    }
  }

  // MARK: Private

  private var validator: AuthorizationRequestValidator
  private var jwsValidatorMock: JWSValidatorMock<AuthorizationRequestJWT>
  private var didResolverSpy: DidResolverHelperProtocolSpy
  private var jwsSignatureValidatorMock: JWSSignatureValidatorProtocolSpy

  private var attestationBoundJwk: JWK {
    JWK.Mock.validSample
  }

  private func createSuccessState() {
    didResolverSpy.getDidFromReturnValue = "did:example:12345"
  }

  private func configureVerifierAttestation(
    attestationSubject: String = "did:example:verifier-subject",
    headerType: String = VerifierAttestationJWT.expectedType,
    trustedDids: [String] = ["did:example:trustedAttestationIssuer"])
    -> AuthorizationRequestValidator
  {
    let attestationJWT = makeVerifierAttestationJWT(subject: attestationSubject, jwk: attestationBoundJwk)
    let attestationHeader = JWSHeader(
      algorithm: JWTAlgorithm.ES256,
      type: headerType,
      keyIdentifier: "did:example:trustedAttestationIssuer#key-1")

    let decoderMock = JWSDecoderMock<VerifierAttestationJWT>(
      jwt: attestationJWT,
      header: attestationHeader)

    Container.shared.jwsDecoder.register { decoderMock }
    Container.shared.jwsSignatureValidator.register { jwsSignatureValidatorMock }
    Container.shared.attestationServiceTrustedDids.register { trustedDids }

    didResolverSpy.getDidFromReturnValue = "did:example:trustedAttestationIssuer"

    return AuthorizationRequestValidator()
  }

  private func makeVerifierAttestationJWT(subject: String, jwk: JWK) -> VerifierAttestationJWT {
    var jwkDict: [String: Any] = [
      "kty": jwk.kty,
      "crv": jwk.crv,
      "x": jwk.x,
      "y": jwk.y,
    ]
    if let alg = jwk.alg { jwkDict["alg"] = alg }
    if let kid = jwk.kid { jwkDict["kid"] = kid }

    let json: [String: Any] = [
      "iss": "did:example:trustedAttestationIssuer",
      "sub": subject,
      "iat": 1722499200,
      "nbf": 1722499200,
      "exp": 1767168000,
      "cnf": ["jwk": jwkDict],
    ]

    let data = try! JSONSerialization.data(withJSONObject: json)
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .secondsSince1970
    return try! decoder.decode(VerifierAttestationJWT.self, from: data)
  }
}
