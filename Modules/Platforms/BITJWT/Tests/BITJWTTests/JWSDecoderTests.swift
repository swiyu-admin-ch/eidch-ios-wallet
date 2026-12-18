import FactoryKit
import Foundation
import Testing
@testable import BITCrypto
@testable import BITJWT
@testable import BITTestingCore

// MARK: - JWSDecoderTests

// swiftlint: disable force_unwrapping force_cast

@Suite(.container)
struct JWSDecoderTests {

  // MARK: Lifecycle

  init() {
    let signatureValidator = JWSSignatureValidatorProtocolSpy()
    Container.shared.jwsSignatureValidator.register { signatureValidator }
    self.signatureValidator = signatureValidator
    decoder = JWSDecoder()
  }

  // MARK: Internal

  @Test
  func decode_validJWS_returnsJWS() throws {
    let data = RegisteredClaimsJWT.Mock.sampleData

    let jws = try decoder.decode(RegisteredClaimsJWT.self, from: data)

    #expect(jws.payload == RegisteredClaimsJWT.Mock.registeredClaims)
    try assertRawPayload(jws.rawPayload, expectedData: RegisteredClaimsJWT.Mock.registeredClaims)

    #expect(jws.header.algorithm == JWTAlgorithm.ES512)
    #expect(jws.header.type == "jwt")
    #expect(jws.header.keyIdentifier == "keyIdentifier")
    #expect(jws.header.jwk == RegisteredClaimsJWT.Mock.jwk)
  }

  @Test
  func decode_doesNotValidateSignature() throws {
    _ = try decoder.decode(RegisteredClaimsJWT.self, from: RegisteredClaimsJWT.Mock.sampleData)

    #expect(signatureValidator.validateCallsCount == 0)
  }

  @Test
  func decodeVerified_validJWS_validatesSignatureBeforeReturningJWS() async throws {
    let data = RegisteredClaimsJWT.Mock.sampleData

    let jws = try await decoder.decodeVerified(RegisteredClaimsJWT.self, from: data)

    #expect(jws.payload == RegisteredClaimsJWT.Mock.registeredClaims)
    try assertRawPayload(jws.rawPayload, expectedData: RegisteredClaimsJWT.Mock.registeredClaims)

    #expect(signatureValidator.validateReceivedRawJWS == String(decoding: data, as: UTF8.self))
  }

  @Test
  func decodeVerified_invalidSignature_throwsSignatureError() async {
    signatureValidator.validateThrowableError = JWSSignatureValidatorError.invalidSignature

    await #expect(throws: JWSSignatureValidatorError.invalidSignature) {
      try await decoder.decodeVerified(RegisteredClaimsJWT.self, from: RegisteredClaimsJWT.Mock.sampleData)
    }
  }

  @Test
  func decodeVerified_invalidPayloadWithInvalidSignature_throwsSignatureError() async {
    let header = Data(#"{"alg":"ES256"}"#.utf8).base64URLEncodedString()
    let payload = Data("not-json".utf8).base64URLEncodedString()
    let signature = Data("signature".utf8).base64URLEncodedString()
    let data = Data("\(header).\(payload).\(signature)".utf8)
    signatureValidator.validateThrowableError = JWSSignatureValidatorError.invalidSignature

    await #expect(throws: JWSSignatureValidatorError.invalidSignature) {
      try await decoder.decodeVerified(RegisteredClaimsJWT.self, from: data)
    }
  }

  @Test
  func decodeVerified_ValidJWSWithIsoDate_ReturnsJWS() async throws {
    let data = RegisteredClaimsJWT.Mock.sampleIsoDate
    let decoder = JWSDecoder(dateDecodingStrategy: .iso8601)

    let jws = try await decoder.decodeVerified(TestDatePayload.self, from: data)

    #expect(jws.payload == TestDatePayload(date: Date(timeIntervalSinceReferenceDate: 0)))
    #expect(jws.header.algorithm == JWTAlgorithm.ES512)
    #expect(jws.header.type == "test")
    #expect(jws.header.keyIdentifier == nil)
    #expect(jws.header.jwk == nil)
  }

  @Test
  func decodeVerified_ValidJWSWithNoType_ReturnsJWS() async throws {
    let data = RegisteredClaimsJWT.Mock.noTypeData

    let jws = try await decoder.decodeVerified(TestEmptyPayload.self, from: data)

    #expect(jws.header.algorithm == JWTAlgorithm.ES512)
    #expect(jws.header.type == nil)
    #expect(jws.header.keyIdentifier == nil)
    #expect(jws.header.jwk == nil)
  }

  @Test
  func decodeVerified_InvalidJWS_ThrowsError() async {
    let data = Data("invalid".utf8)

    await #expect(throws: DecodingError.self) {
      try await decoder.decodeVerified(RegisteredClaimsJWT.self, from: data)
    }
  }

  @Test
  func decodeVerified_NoneAlgorithm_ThrowsError() async {
    let data = RegisteredClaimsJWT.Mock.noneAlgorithmData

    await #expect(throws: DecodingError.self) {
      try await decoder.decodeVerified(RegisteredClaimsJWT.self, from: data)
    }
  }

  @Test
  func decodeVerified_InvalidAlgorithm_ThrowsError() async {
    let data = RegisteredClaimsJWT.Mock.invalidAlgorithmData

    await #expect(throws: JWSHeaderError.algorithmNotFound) {
      try await decoder.decodeVerified(RegisteredClaimsJWT.self, from: data)
    }
  }

  @Test
  func decodeVerified_InvalidType_ThrowsError() async {
    let data = RegisteredClaimsJWT.Mock.invalidTypeData

    await #expect(throws: JWSDecoderError.invalidType) {
      try await decoder.decodeVerified(RegisteredClaimsJWT.self, from: data)
    }
  }

  @Test
  func decodeVerified_ValidJWSWithAlternativeAcceptedType_ReturnsJWS() async throws {
    let data = RegisteredClaimsJWT.Mock.invalidTypeData

    let jws = try await decoder.decodeVerified(TestAlternativeTypePayload.self, from: data)

    #expect(jws.header.type == "invalid")
    #expect(jws.payload.test == "value")
  }

  @Test
  func decodeVerified_MissingTypeWithAcceptedTypes_ThrowsError() async {
    let data = RegisteredClaimsJWT.Mock.noTypeData

    await #expect(throws: JWSDecoderError.invalidType) {
      try await decoder.decodeVerified(TestTypedEmptyPayload.self, from: data)
    }
  }

  // MARK: Private

  private var decoder: JWSDecoder
  private let signatureValidator: JWSSignatureValidatorProtocolSpy

  private func assertRawPayload(_ rawPayload: String, expectedData: RegisteredClaimsJWT) throws {
    let rawPayloadData = rawPayload.data(using: .utf8)!
    let payload = try JSONSerialization.jsonObject(with: rawPayloadData, options: []) as! [String: Any]
    #expect(payload.count == 7)
    #expect(payload[RegisteredClaimsJWT.CodingKeys.issuer.rawValue] as? String == expectedData.issuer)
    #expect(payload[RegisteredClaimsJWT.CodingKeys.subject.rawValue] as? String == expectedData.subject)
    #expect(payload[RegisteredClaimsJWT.CodingKeys.audience.rawValue] as? String == expectedData.audience)
    #expect(payload[RegisteredClaimsJWT.CodingKeys.expiredAt.rawValue] as? TimeInterval == expectedData.expiredAt?.timeIntervalSince1970)
    #expect(payload[RegisteredClaimsJWT.CodingKeys.activatedAt.rawValue] as? TimeInterval == expectedData.activatedAt?.timeIntervalSince1970)
    #expect(payload[RegisteredClaimsJWT.CodingKeys.issuedAt.rawValue] as? TimeInterval == expectedData.issuedAt?.timeIntervalSince1970)
    #expect(payload["test"] as? String == "value")
  }

}

// MARK: - TestDatePayload

private struct TestDatePayload: JWT {

  // MARK: Lifecycle

  init(date: Date) {
    self.date = date
  }

  // MARK: Internal

  enum CodingKeys: String, CodingKey {
    case date
  }

  let type: String? = "test"

  var issuer: String? {
    nil
  }

  var audience: String? {
    nil
  }

  var subject: String? {
    nil
  }

  var issuedAt: Date? {
    nil
  }

  var expiredAt: Date? {
    nil
  }

  var activatedAt: Date? {
    nil
  }

  // MARK: Private

  private let date: Date

}

// MARK: - TestEmptyPayload

private struct TestEmptyPayload: JWT {

  enum CodingKeys: CodingKey {}

  let type: String? = nil

  var issuer: String? {
    nil
  }

  var audience: String? {
    nil
  }

  var subject: String? {
    nil
  }

  var issuedAt: Date? {
    nil
  }

  var expiredAt: Date? {
    nil
  }

  var activatedAt: Date? {
    nil
  }

}

// MARK: - TestAlternativeTypePayload

private struct TestAlternativeTypePayload: JWT {

  enum CodingKeys: String, CodingKey {
    case test
  }

  let test: String

  let type: String? = "test"

  var acceptedTypes: [String]? {
    [type, "invalid"].compactMap { $0 }
  }

  var issuer: String? {
    nil
  }

  var audience: String? {
    nil
  }

  var subject: String? {
    nil
  }

  var issuedAt: Date? {
    nil
  }

  var expiredAt: Date? {
    nil
  }

  var activatedAt: Date? {
    nil
  }
}

// MARK: - TestTypedEmptyPayload

private struct TestTypedEmptyPayload: JWT {

  enum CodingKeys: CodingKey {}

  let type: String? = "test"

  var issuer: String? {
    nil
  }

  var audience: String? {
    nil
  }

  var subject: String? {
    nil
  }

  var issuedAt: Date? {
    nil
  }

  var expiredAt: Date? {
    nil
  }

  var activatedAt: Date? {
    nil
  }
}

// swiftlint: enable force_unwrapping force_cast
