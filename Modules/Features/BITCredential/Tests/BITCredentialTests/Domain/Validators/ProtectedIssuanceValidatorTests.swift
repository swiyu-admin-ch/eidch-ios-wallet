// swiftlint:disable implicitly_unwrapped_optional force_unwrapping

import BITClaimsPathPointer
import BITCore
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnyCredentialFormat
@testable import BITCredential
@testable import BITJWT
@testable import BITOpenID
@testable import BITTestingCore

@Suite(.container)
struct ProtectedIssuanceValidatorTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    success()
    validator = ProtectedIssuanceValidator()
  }

  // MARK: Internal

  @Test
  func validate_unprotected_doesNotValidate() async throws {
    trustStatementRepository.fetchProtectedIssuanceTrustListStatementForReturnValue = ProtectedIssuanceTrustListStatementJWT.Mock.unprotected

    try await validator(issuerDid: anyCredentialMock.issuer, vcSchemaId: anyCredentialMock.vcSchemaId, metadataWrapper: makeMetadataWrapper())

    #expect(trustStatementRepository.fetchProtectedIssuanceTrustListStatementForCallsCount == 1)
    #expect(trustStatementRepository.fetchProtectedIssuanceTrustListStatementForReceivedSubjectDid == anyCredentialMock.issuer)
  }

  @Test
  func validate_protected_validatesPiaTS() async throws {
    let authorizationTrustStatement = ProtectedIssuanceAuthorizationTrustStatementJWT.Mock.sample

    try await validator(
      issuerDid: anyCredentialMock.issuer,
      vcSchemaId: anyCredentialMock.vcSchemaId,
      metadataWrapper: makeMetadataWrapper(authorizationTrustStatements: [authorizationTrustStatement]))

    #expect(trustStatementRepository.fetchProtectedIssuanceTrustListStatementForCallsCount == 1)
    #expect(trustStatementValidator.validateCallsCount == 1)
    #expect(trustStatementValidator.validateForCallsCount == 1)
    #expect(trustStatementValidator.validateForReceivedTrustStatement == authorizationTrustStatement)
    #expect(trustStatementValidator.validateForReceivedSubjectDid == anyCredentialMock.issuer)
  }

  @Test
  func validate_oneInvalidSignature_acceptsOtherValidPiaTS() async throws {
    let invalid = ProtectedIssuanceAuthorizationTrustStatementJWT.Mock.otherSubject
    let valid = ProtectedIssuanceAuthorizationTrustStatementJWT.Mock.sample
    trustStatementValidator.validateForClosure = { statement, _ in
      if statement == invalid { throw JWSSignatureValidatorError.invalidSignature }
    }
    let metadata = try makeMetadataWrapper(authorizationTrustStatements: [ProtectedIssuanceAuthorizationTrustStatementJWT.Mock.otherVct, invalid, valid])
    try await validator(issuerDid: anyCredentialMock.issuer, vcSchemaId: anyCredentialMock.vcSchemaId, metadataWrapper: metadata)

    #expect(trustStatementValidator.validateForCallsCount == 2)
    #expect(trustStatementValidator.validateForReceivedTrustStatement == valid)
  }

  @Test
  func validate_protectedWithAllPiaTSInvalid_throwsUnauthorizedIssuance() async throws {
    trustStatementValidator.validateForThrowingError = TestingError.error
    let statements = [ProtectedIssuanceAuthorizationTrustStatementJWT.Mock.sample, ProtectedIssuanceAuthorizationTrustStatementJWT.Mock.otherSubject]

    await #expect(throws: GovernanceError.unauthorizedIssuance) {
      try await validator(
        issuerDid: anyCredentialMock.issuer,
        vcSchemaId: anyCredentialMock.vcSchemaId,
        metadataWrapper: makeMetadataWrapper(authorizationTrustStatements: statements))
    }
    #expect(trustStatementValidator.validateForCallsCount == 2)
  }

  @Test
  func validate_protectedWithPiaTSOtherVct_throws() async throws {
    await #expect(throws: GovernanceError.unauthorizedIssuance) {
      try await validator(
        issuerDid: anyCredentialMock.issuer,
        vcSchemaId: anyCredentialMock.vcSchemaId,
        metadataWrapper: makeMetadataWrapper(authorizationTrustStatements: [ProtectedIssuanceAuthorizationTrustStatementJWT.Mock.otherVct]))
    }
  }

  @Test
  func validate_protectedWithoutPiaTS_throws() async throws {
    await #expect(throws: GovernanceError.unauthorizedIssuance) {
      try await validator(issuerDid: anyCredentialMock.issuer, vcSchemaId: anyCredentialMock.vcSchemaId, metadataWrapper: makeMetadataWrapper())
    }
  }

  @Test
  func validate_trustListRepositoryThrows_throws() async throws {
    trustStatementRepository.fetchProtectedIssuanceTrustListStatementForThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await validator(issuerDid: anyCredentialMock.issuer, vcSchemaId: anyCredentialMock.vcSchemaId, metadataWrapper: makeMetadataWrapper())
    }
  }

  @Test
  func validate_trustListValidationThrows_throws() async throws {
    trustStatementValidator.validateThrowingError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await validator(issuerDid: anyCredentialMock.issuer, vcSchemaId: anyCredentialMock.vcSchemaId, metadataWrapper: makeMetadataWrapper())
    }
  }

  // MARK: Private

  private let anyCredentialMock = MockAnyCredential()

  private var validator: ProtectedIssuanceValidator!
  private var trustStatementRepository: TrustStatementRepositoryProtocolSpy!
  private var trustStatementValidator: TrustStatementValidatorProtocolSpy<ProtectedIssuanceAuthorizationTrustStatementJWT>!

  private mutating func registerMocks() {
    let trustStatementRepository = TrustStatementRepositoryProtocolSpy()
    let trustStatementValidator = TrustStatementValidatorProtocolSpy<ProtectedIssuanceAuthorizationTrustStatementJWT>()

    self.trustStatementRepository = trustStatementRepository
    self.trustStatementValidator = trustStatementValidator

    Container.shared.trustStatementRepository.register { trustStatementRepository }
    Container.shared.trustStatementValidator.register { trustStatementValidator }
  }

  private func success() {
    trustStatementRepository.fetchProtectedIssuanceTrustListStatementForReturnValue = ProtectedIssuanceTrustListStatementJWT.Mock.sample
  }

  private func makeMetadataWrapper(
    authorizationTrustStatements: [ProtectedIssuanceAuthorizationTrustStatement] = []) throws
    -> CredentialIssuerMetadataWrapper
  {
    var selectedCredential = MockAnyCredentialConfigurationSupported()
    selectedCredential.protectedIssuanceAuthorizationTrustStatements = authorizationTrustStatements

    let metadata = CredentialIssuerMetadata.Mock.sample.changing(\.credentialConfigurationsSupported, to: ["configuration": selectedCredential])
    let metadataJws = CredentialIssuerMetadataJWT.Mock.createJWS(from: metadata)
    return try CredentialIssuerMetadataWrapper(credentialConfigurationId: "configuration", metadataJws: metadataJws)
  }
}
