import FactoryKit
import Testing
@testable import BITJWT
@testable import BITOpenID
@testable import BITTestingCore

@Suite(.container)
struct ActorIdentityValidatorTests {

  // MARK: Lifecycle

  init() {
    let trustStatementValidatorSpy = TrustStatementValidatorProtocolSpy<IdentityTrustStatementJWT>()
    self.trustStatementValidatorSpy = trustStatementValidatorSpy
    let didResolverHelperSpy = DidResolverHelperProtocolSpy()
    self.didResolverHelperSpy = didResolverHelperSpy
    didResolverHelperSpy.getDidFromReturnValue = actorDidMock

    Container.shared.trustStatementValidator.register { trustStatementValidatorSpy }
    Container.shared.didResolverHelper.register { didResolverHelperSpy }
    Container.shared.trustEnvironmentDidRegex.register { #/^did:example:actor$/# }

    validator = ActorIdentityValidator()
  }

  // MARK: Internal

  @Test
  func validate_validIdentityTrustStatement_validatesActor() async throws {
    try await validator.validate(metadataJwsMock)

    #expect(didResolverHelperSpy.getDidFromCallsCount == 1)
    #expect(didResolverHelperSpy.getDidFromReceivedKid == metadataJwsMock.header.keyIdentifier)
    #expect(trustStatementValidatorSpy.validateForCallsCount == 1)
    #expect(trustStatementValidatorSpy.validateForReceivedTrustStatement == metadataJwsMock.payload.credentialIssuerMetadata.identityTrustStatement)
    #expect(trustStatementValidatorSpy.validateForReceivedSubjectDid == actorDidMock)
  }

  @Test
  func validate_noIdentityTrustStatement_throwsUnverifiedActor() async throws {
    await #expect(throws: GovernanceError.unverifiedActor) {
      try await validator.validate(metadataJwsWithoutIdentityTrustStatementMock)
    }
  }

  @Test
  func validate_didResolutionThrows_throws() async {
    didResolverHelperSpy.getDidFromThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await validator.validate(metadataJwsMock)
    }
  }

  @Test
  func validate_invalidIdentityTrustStatement_throwsUnverifiedActor() async {
    trustStatementValidatorSpy.validateForThrowingError = TrustStatementValidatorError.validationFailed

    await #expect(throws: GovernanceError.unverifiedActor) {
      try await validator.validate(metadataJwsMock)
    }
  }

  @Test
  func validate_validatorThrows_rethrows() async {
    trustStatementValidatorSpy.validateForThrowingError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await validator.validate(metadataJwsMock)
    }
  }

  @Test
  func validate_externalActor_throwsUnknownRegistry() async {
    didResolverHelperSpy.getDidFromReturnValue = externalActorDidMock

    await #expect(throws: GovernanceError.unknownRegistry) {
      try await validator.validate(metadataJwsMock)
    }

    #expect(trustStatementValidatorSpy.validateForCallsCount == 0)
  }

  @Test
  func validate_externalActorWithoutIdTS_throwsUnknownRegistry() async {
    didResolverHelperSpy.getDidFromReturnValue = externalActorDidMock

    await #expect(throws: GovernanceError.unknownRegistry) {
      try await validator.validate(metadataJwsWithoutIdentityTrustStatementMock)
    }

    #expect(trustStatementValidatorSpy.validateForCallsCount == 0)
  }

  @Test
  func validateIdentityTrustStatement_validIdentityTrustStatement_validates() async throws {
    try await validator.validate(identityTrustStatementMock, for: actorDidMock)

    #expect(trustStatementValidatorSpy.validateForCallsCount == 1)
  }

  @Test
  func validateIdentityTrustStatement_externalActor_throwsUnknownRegistry() async {
    await #expect(throws: GovernanceError.unknownRegistry) {
      try await validator.validate(identityTrustStatementMock, for: externalActorDidMock)
    }

    #expect(trustStatementValidatorSpy.validateForCallsCount == 0)
  }

  @Test
  func validate_matchingCredentialIssuerDid_validates() throws {
    try validator.validate(issuerDid: actorDidMock, metadataJws: metadataJwsMock)

    #expect(didResolverHelperSpy.getDidFromCallsCount == 1)
    #expect(didResolverHelperSpy.getDidFromReceivedKid == metadataJwsMock.header.keyIdentifier)
  }

  @Test
  func validateCredentialIssuerDid_didResolverThrows_throws() {
    didResolverHelperSpy.getDidFromThrowableError = TestingError.error

    #expect(throws: TestingError.error) {
      try validator.validate(
        issuerDid: actorDidMock,
        metadataJws: metadataJwsMock)
    }
  }

  @Test
  func validate_mismatchingCredentialIssuerDid_throwsUnverifiedActor() {
    #expect(throws: GovernanceError.unverifiedActor) {
      try validator.validate(issuerDid: externalActorDidMock, metadataJws: metadataJwsMock)
    }

    #expect(didResolverHelperSpy.getDidFromCallsCount == 1)
    #expect(didResolverHelperSpy.getDidFromReceivedKid == metadataJwsMock.header.keyIdentifier)
  }

  // MARK: Private

  private let metadataJwsMock = CredentialIssuerMetadataJWT.Mock.sample
  private let metadataJwsWithoutIdentityTrustStatementMock: JWS<CredentialIssuerMetadataJWT> = {
    var metadata = CredentialIssuerMetadata.Mock.sample
    metadata.identityTrustStatement = nil
    return CredentialIssuerMetadataJWT.Mock.createJWS(from: metadata)
  }()

  private let identityTrustStatementMock = IdentityTrustStatementJWT.Mock.validSample

  private let actorDidMock = "did:example:actor"
  private let externalActorDidMock = "did:example:external"

  private let trustStatementValidatorSpy: TrustStatementValidatorProtocolSpy<IdentityTrustStatementJWT>
  private let didResolverHelperSpy: DidResolverHelperProtocolSpy
  private let validator: ActorIdentityValidator
}
