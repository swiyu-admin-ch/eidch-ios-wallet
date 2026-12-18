import FactoryKit
import Foundation
import Testing
@testable import BITJWT
@testable import BITTestingCore

// MARK: - JWSValidatorTests

@Suite(.container)
struct JWSValidatorTests {

  // MARK: Lifecycle

  init() {
    Container.shared.currentDate.register { Self.dateMock }
    Container.shared.dateBuffer.register { 0 }
    let signatureValidator = JWSSignatureValidatorProtocolSpy()
    Container.shared.jwsSignatureValidator.register { signatureValidator }
    self.signatureValidator = signatureValidator
    validator = JWSValidator()
  }

  // MARK: Internal

  @Test
  func validate_validDatesAndSignature_doesNotThrow() async throws {
    let jws = Self.createJws(from: RegisteredClaimsJWT(expiredAt: Self.dateMock, activatedAt: Self.dateMock))

    try await validator.validate(jws)

    #expect(signatureValidator.validateCallsCount == 1)
    #expect(signatureValidator.validateReceivedRawJWS == jws.rawJWS)
  }

  @Test
  func validate_invalidSignature_throwsSignatureError() async {
    signatureValidator.validateThrowableError = JWSSignatureValidatorError.invalidSignature
    let jws = Self.createJws(from: RegisteredClaimsJWT(expiredAt: Self.dateMock, activatedAt: Self.dateMock))

    await #expect(throws: JWSSignatureValidatorError.invalidSignature) {
      try await validator.validate(jws)
    }
  }

  @Test
  func validate_expired_throwsExpired() async {
    let jws = Self.createJws(from: RegisteredClaimsJWT(expiredAt: Self.dateMock.addingTimeInterval(-1), activatedAt: Self.dateMock))

    await #expect(throws: JWSValidatorError.expired) {
      try await validator.validate(jws)
    }
  }

  @Test
  func validateDate_validActivatedAtAndExpiredAt_doesNotThrow() throws {
    let jws = Self.createJws(from: RegisteredClaimsJWT(expiredAt: Self.dateMock, activatedAt: Self.dateMock))

    try validator.validateDate(jws)
  }

  @Test
  func validateDate_validActivatedAtAndInvalidExpiredAt_throwsExpired() {
    let jws = Self.createJws(from: RegisteredClaimsJWT(expiredAt: Self.dateMock.addingTimeInterval(-1), activatedAt: Self.dateMock))

    #expect(throws: JWSValidatorError.expired) {
      try validator.validateDate(jws)
    }
  }

  @Test
  func validateDate_invalidActivatedAtAndValidExpiredAt_throwsNotYetActivated() {
    let jws = Self.createJws(from: RegisteredClaimsJWT(expiredAt: Self.dateMock, activatedAt: Self.dateMock.addingTimeInterval(1)))

    #expect(throws: JWSValidatorError.notYetActivated) {
      try validator.validateDate(jws)
    }
  }

  @Test
  func validateDate_validActivatedAt_doesNotThrow() throws {
    let jws = Self.createJws(from: RegisteredClaimsJWT(activatedAt: Self.dateMock))

    try validator.validateDate(jws)
  }

  @Test
  func validateDate_validActivatedAtWithBuffer_doesNotThrow() throws {
    let jws = Self.createJws(from: RegisteredClaimsJWT(activatedAt: Self.dateMock.addingTimeInterval(10)))

    try validator.validateDate(jws, activationBuffer: 10)
  }

  @Test
  func validateDate_invalidActivatedAt_throwsNotYetActivated() {
    let jws = Self.createJws(from: RegisteredClaimsJWT(activatedAt: Self.dateMock.addingTimeInterval(1)))

    #expect(throws: JWSValidatorError.notYetActivated) {
      try validator.validateDate(jws)
    }
  }

  @Test
  func validateDate_invalidActivatedAtWithBuffer_doesNotThrow() throws {
    let jws = Self.createJws(from: RegisteredClaimsJWT(activatedAt: Self.dateMock.addingTimeInterval(9)))

    try validator.validateDate(jws, activationBuffer: 10)
  }

  @Test
  func validateDate_validIssuedAt_doesNotThrow() throws {
    let jws = Self.createJws(from: RegisteredClaimsJWT(issuedAt: Self.dateMock.addingTimeInterval(-1)))

    try validator.validateDate(jws)
  }

  @Test
  func validateDate_invalidIssuedAt_throwsIssuedAtInFuture() {
    let jws = Self.createJws(from: RegisteredClaimsJWT(issuedAt: Self.dateMock.addingTimeInterval(1)))

    #expect(throws: JWSValidatorError.issuedAtInFuture) {
      try validator.validateDate(jws)
    }
  }

  @Test
  func validateDate_validIssuedAtWithBuffer_doesNotThrow() throws {
    let jws = Self.createJws(from: RegisteredClaimsJWT(issuedAt: Self.dateMock.addingTimeInterval(9)))

    try validator.validateDate(jws, activationBuffer: 10)
  }

  @Test
  func validateDate_validExpiredAt_doesNotThrow() throws {
    let jws = Self.createJws(from: RegisteredClaimsJWT(expiredAt: Self.dateMock))

    try validator.validateDate(jws)
  }

  @Test
  func validateDate_invalidExpiredAt_throwsExpired() {
    let jws = Self.createJws(from: RegisteredClaimsJWT(expiredAt: Self.dateMock.addingTimeInterval(-1)))

    #expect(throws: JWSValidatorError.expired) {
      try validator.validateDate(jws)
    }
  }

  @Test
  func validateDate_noDates_doesNotThrow() throws {
    let jws = Self.createJws(from: RegisteredClaimsJWT())

    try validator.validateDate(jws)
  }

  // MARK: Private

  private static let dateMock = Date(timeIntervalSince1970: 1_750_000_000)

  private let validator: JWSValidator

  private let signatureValidator: JWSSignatureValidatorProtocolSpy

  private static func createJws(from payload: RegisteredClaimsJWT) -> JWS<RegisteredClaimsJWT> {
    JWS(payload: payload, rawPayload: "rawPayload", rawJWS: "rawJWS", header: JWSHeader(algorithm: JWTAlgorithm.ES256, keyIdentifier: "did:tdw:example.com#key-id"))
  }
}
