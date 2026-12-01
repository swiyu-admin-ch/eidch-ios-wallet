// swiftlint:disable implicitly_unwrapped_optional force_unwrapping
import FactoryKit
import XCTest
@testable import BITAnyCredentialFormat
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITCrypto
@testable import BITJWT
@testable import BITOpenID
@testable import BITTestingCore
@testable import BITVault

final class FetchDeferredCredentialServiceTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    Container.shared.reset()
    registerMocks()
    service = FetchDeferredCredentialService()
    success()
  }

  func testCallAsFunction_success() async throws {
    let (metadataJws, result) = try await service(for: deferredCredentialMock)

    XCTAssertEqual(metadataJws, metadataJwsMock)

    if case .credential(let credentials) = result {
      XCTAssertEqual(credentials.first?.raw, anyCredential.raw)
    } else {
      XCTFail("Expected credential result")
    }

    XCTAssertEqual(fetchMetadataUseCaseSpy.callAsFunctionForCallsCount, 1)
    XCTAssertEqual(fetchMetadataUseCaseSpy.callAsFunctionForReceivedIssuerURL, deferredCredentialMock.issuerUrl)
    XCTAssertEqual(credentialEncryptionContextGeneratorSpy.callAsFunctionForReceivedMetadata, metadataJwsMock.payload.credentialIssuerMetadata)

    guard let arguments = openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestReceivedArguments else {
      XCTFail("No arguments received")
      return
    }
    XCTAssertEqual(arguments.context.authorization.accessToken.accessToken, deferredCredentialMock.authentication.accessToken)
    XCTAssertEqual(arguments.context.format, deferredCredentialMock.format)
    XCTAssertEqual(arguments.context.deferredCredentialEndpoint, Self.deferredCredentialEndpoint)
    XCTAssertEqual(arguments.context.authorization.refreshToken, deferredCredentialMock.authentication.refreshToken)
    XCTAssertEqual(arguments.context.credentialEncryptionContext.credentialResponseEncryptionAlgorithm, credentialEncryptionContextMock.credentialResponseEncryptionAlgorithm)
    XCTAssertEqual(arguments.context.credentialEncryptionContext.credentialResponseEncryptionZipValue, credentialEncryptionContextMock.credentialResponseEncryptionZipValue)
    XCTAssertEqual(arguments.context.credentialEncryptionContext.responseKeyPair, credentialEncryptionContextMock.responseKeyPair)

    XCTAssertEqual(arguments.deferredCredentialRequest.transactionId, deferredCredentialMock.transactionId)
    XCTAssertEqual(arguments.deferredCredentialRequest.credentialResponseEncryption.enc, credentialEncryptionContextMock.credentialResponseEncryptionAlgorithm.rawValue)
    XCTAssertEqual(arguments.deferredCredentialRequest.credentialResponseEncryption.zip, credentialEncryptionContextMock.credentialResponseEncryptionZipValue?.rawValue)
  }

  func testCallAsFunction_hardwareBoundDPoP_resolvesSecureEnclaveKeyPair() async throws {
    let dpopBinding = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .hardware)
    keyManagerSpy.getKeyPairWithIdentifierAlgorithmQueryReturnValue = Self.vaultKeyPair(for: dpopBinding.id)

    _ = try await service(for: DeferredCredential.Mock.sample(dpopBinding: dpopBinding))

    XCTAssertEqual(keyManagerSpy.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.identifier, dpopBinding.id.uuidString)
    let authorization = openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestReceivedArguments?.context.authorization
    XCTAssertEqual(authorization?.dpopKeyPair?.identifier, dpopBinding.id.uuidString)
    XCTAssertEqual(authorization?.dpopKeyPair?.options?.contains(.secureEnclave), true)
  }

  func testCallAsFunction_softwareBoundDPoP_resolvesNonSecureEnclaveKeyPair() async throws {
    let dpopBinding = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .software)
    keyManagerSpy.getKeyPairWithIdentifierAlgorithmQueryReturnValue = Self.vaultKeyPair(for: dpopBinding.id)

    _ = try await service(for: DeferredCredential.Mock.sample(dpopBinding: dpopBinding))

    XCTAssertEqual(keyManagerSpy.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.identifier, dpopBinding.id.uuidString)
    let authorization = openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestReceivedArguments?.context.authorization
    XCTAssertEqual(authorization?.dpopKeyPair?.identifier, dpopBinding.id.uuidString)
    XCTAssertNotEqual(authorization?.dpopKeyPair?.options?.contains(.secureEnclave), true)
  }

  func testCallAsFunction_fetchMetadataThrows_throwsError() async {
    fetchMetadataUseCaseSpy.callAsFunctionForThrowableError = TestingError.error

    do {
      _ = try await service(for: deferredCredentialMock)
      XCTFail("Expected error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testCallAsFunction_invalidActorIdentity_terminatesInteraction() async {
    fetchMetadataUseCaseSpy.callAsFunctionForThrowableError = GovernanceError.unverifiedActor

    do {
      _ = try await service(for: deferredCredentialMock)
      XCTFail("Expected unverified actor error")
    } catch {
      XCTAssertEqual(error as? GovernanceError, .unverifiedActor)
      XCTAssertFalse(credentialEncryptionContextGeneratorSpy.callAsFunctionForCalled)
      XCTAssertFalse(openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestCalled)
    }
  }

  func testCallAsFunction_credentialEncryptionContextGeneratorThrows_throwsError() async {
    credentialEncryptionContextGeneratorSpy.callAsFunctionForThrowableError = TestingError.error

    do {
      _ = try await service(for: deferredCredentialMock)
      XCTFail("Expected error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testCallAsFunction_missingDeferredCredentialEndpoint_throws() async {
    fetchMetadataUseCaseSpy.callAsFunctionForReturnValue = Self.makeMetadataJws(deferredCredentialEndpoint: nil)

    do {
      _ = try await service(for: deferredCredentialMock)
      XCTFail("Expected error")
    } catch {
      XCTAssertEqual(error as? FetchDeferredCredentialServiceError, .missingDeferredCredentialURL)
      XCTAssertFalse(openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestCalled)
    }
  }

  func testCallAsFunction_accessTokenIsExpired_renewTokenAndRetry() async throws {
    openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestClosure = { _, _ in
      if self.openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestCallsCount == 1 {
        throw OpenID4VCIRepositoryError.expiredAccessToken
      }

      return .credential([self.anyCredential])
    }

    let (_, _) = try await service(for: deferredCredentialMock)

    XCTAssertEqual(openID4VCIRepositorySpy.fetchOpenIdConfigurationFromCallsCount, 1)
    XCTAssertEqual(openID4VCIRepositorySpy.fetchOpenIdConfigurationFromReceivedIssuerURL, deferredCredentialMock.issuerUrl)

    XCTAssertEqual(openID4VCIRepositorySpy.refreshAccessTokenFromRefreshTokenDpopKeyPairDpopNonceCallsCount, 1)
    XCTAssertEqual(openID4VCIRepositorySpy.refreshAccessTokenFromRefreshTokenDpopKeyPairDpopNonceReceivedArguments?.refreshToken, deferredCredentialMock.authentication.refreshToken)
    XCTAssertEqual(openID4VCIRepositorySpy.refreshAccessTokenFromRefreshTokenDpopKeyPairDpopNonceReceivedArguments?.url, OpenIdConfiguration.Mock.sample.tokenEndpoint)
    XCTAssertNotNil(openID4VCIRepositorySpy.refreshAccessTokenFromRefreshTokenDpopKeyPairDpopNonceReceivedArguments?.dpopKeyPair)
    XCTAssertEqual(openID4VCIRepositorySpy.refreshAccessTokenFromRefreshTokenDpopKeyPairDpopNonceReceivedArguments?.dpopNonce, Self.dpopNonce)

    XCTAssertEqual(openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestCallsCount, 2)
    guard let arguments = openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestReceivedArguments else {
      XCTFail("No arguments received")
      return
    }
    XCTAssertEqual(arguments.context.authorization.accessToken.accessToken, AccessToken.Mock.sample.accessToken)
    XCTAssertEqual(arguments.context.authorization.refreshToken, AccessToken.Mock.sample.refreshToken)
    XCTAssertEqual(arguments.deferredCredentialRequest.transactionId, deferredCredentialMock.transactionId)
    XCTAssertEqual(arguments.deferredCredentialRequest.credentialResponseEncryption.enc, credentialEncryptionContextMock.credentialResponseEncryptionAlgorithm.rawValue)
  }

  func testCallAsFunction_accessTokenIsExpiredWithDPoP_refreshesWithDPoPAndPreservesRefreshToken() async throws {
    let deferredCredential = try DeferredCredential.Mock.sample(
      dpopBinding: KeyBinding(
        id: XCTUnwrap(UUID(uuidString: dpopKeyPairMock.identifier)),
        algorithm: dpopKeyPairMock.algorithm.rawValue,
        bindingType: .software))

    fetchMetadataUseCaseSpy.callAsFunctionForReturnValue = metadataJwsMock
    openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestClosure = { _, _ in
      if self.openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestCallsCount == 1 {
        throw OpenID4VCIRepositoryError.expiredAccessToken
      }

      return .deferred(DeferredCredentialContext.Mock.sample)
    }
    openID4VCIRepositorySpy.refreshAccessTokenFromRefreshTokenDpopKeyPairDpopNonceReturnValue = refreshedAuthorizationWithoutRefreshTokenMock

    let (_, result) = try await service(for: deferredCredential)

    XCTAssertEqual(openID4VCIRepositorySpy.fetchNonceFromCallsCount, 3)
    XCTAssertEqual(keyManagerSpy.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.identifier, dpopKeyPairMock.identifier)
    XCTAssertEqual(keyManagerSpy.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.algorithm, dpopKeyPairMock.algorithm)
    XCTAssertNil(keyManagerSpy.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.query)
    XCTAssertEqual(openID4VCIRepositorySpy.refreshAccessTokenFromRefreshTokenDpopKeyPairDpopNonceReceivedArguments?.dpopKeyPair?.identifier, dpopKeyPairMock.identifier)
    XCTAssertEqual(openID4VCIRepositorySpy.refreshAccessTokenFromRefreshTokenDpopKeyPairDpopNonceReceivedArguments?.dpopNonce, Self.dpopNonce)
    XCTAssertEqual(openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestReceivedArguments?.context.authorization.dpopKeyPair?.identifier, dpopKeyPairMock.identifier)
    XCTAssertEqual(openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestReceivedArguments?.context.authorization.resourceServerDPoPNonce, Self.dpopNonce)
    XCTAssertEqual(openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestReceivedArguments?.context.authorization.refreshToken, DeferredCredential.Mock.refreshToken)

    if case .deferred(let deferred) = result {
      XCTAssertEqual(deferred.accessToken.refreshToken, AccessToken.Mock.sample.refreshToken)
    } else {
      XCTFail("Expected deferred result")
    }
  }

  func testCallAsFunction_accessTokenIsExpiredWithoutRefreshToken_throwsMissingRefreshToken() async {
    openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestThrowableError = OpenID4VCIRepositoryError.expiredAccessToken

    do {
      _ = try await service(for: .Mock.sampleWithoutRefreshToken)
    } catch {
      XCTAssertEqual(error as? FetchDeferredCredentialServiceError, .missingRefreshToken)
      XCTAssertEqual(openID4VCIRepositorySpy.fetchOpenIdConfigurationFromCallsCount, 0)
      XCTAssertEqual(openID4VCIRepositorySpy.refreshAccessTokenFromRefreshTokenDpopKeyPairDpopNonceCallsCount, 0)
      XCTAssertEqual(openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestCallsCount, 1)
    }
  }

  // MARK: Private

  private static let deferredCredentialEndpoint = URL(string: "https://deferred")!
  private static let nonceEndpoint = URL(string: "https://nonce")!
  private static let dpopNonce = "dpopNonce"

  private var openID4VCIRepositorySpy: OpenID4VCIRepositoryProtocolSpy!
  private var trustStatementValidatorSpy: TrustStatementValidatorProtocolSpy<IdentityTrustStatementJWT>!
  private var credentialEncryptionContextGeneratorSpy: CredentialEncryptionContextGeneratorProtocolSpy!
  private var keyManagerSpy: KeyManagerProtocolSpy!
  private var fetchMetadataUseCaseSpy: FetchMetadataUseCaseProtocolSpy!
  private var service: FetchDeferredCredentialService!

  private let deferredCredentialMock = DeferredCredential.Mock.sample
  private let anyCredential: AnyCredential = MockAnyCredential()

  private let metadataJwsMock = makeMetadataJws(deferredCredentialEndpoint: deferredCredentialEndpoint)
  private let credentialEncryptionContextMock = CredentialEncryptionContext(
    issuerPublicKey: JWK.Mock.build(alg: KeyManagementAlgorithm.ECDH_ES.rawValue),
    credentialRequestEncryptionAlgorithm: .A256GCM,
    credentialRequestEncryptionZipValue: .deflate,
    responseKeyPair: VaultKeyPair.Mock.ES256,
    credentialResponseEncryptionAlgorithm: .A256GCM,
    credentialResponseEncryptionZipValue: .deflate)
  private let dpopKeyPairMock = VaultKeyPair.Mock.ES256

  private var refreshedAuthorizationWithoutRefreshTokenMock: IssuanceAuthorization {
    IssuanceAuthorization(
      accessToken: AccessToken(
        accessToken: AccessToken.Mock.sample.accessToken,
        tokenType: AccessToken.Mock.sample.tokenType),
      dpopKeyPair: dpopKeyPairMock)
  }

  private static func vaultKeyPair(for id: UUID) -> VaultKeyPair {
    VaultKeyPair(
      identifier: id.uuidString,
      privateKey: VaultKeyPair.Mock.ES256.privateKey,
      algorithm: .eciesEncryptionStandardVariableIVX963SHA256AESGCM)
  }

  private static func makeMetadataJws(
    nonceEndpoint: URL = nonceEndpoint,
    deferredCredentialEndpoint: URL? = deferredCredentialEndpoint)
    -> JWS<CredentialIssuerMetadataJWT>
  {
    var metadata = CredentialIssuerMetadata.Mock.sample
    metadata = metadata.changing(\.nonceEndpoint, to: nonceEndpoint)
    metadata = metadata.changing(\.deferredCredentialEndpoint, to: deferredCredentialEndpoint)
    return CredentialIssuerMetadataJWT.Mock.createJWS(from: metadata)
  }

  private func registerMocks() {
    let openID4VCIRepositorySpy = OpenID4VCIRepositoryProtocolSpy()
    self.openID4VCIRepositorySpy = openID4VCIRepositorySpy
    let trustStatementValidatorSpy = TrustStatementValidatorProtocolSpy<IdentityTrustStatementJWT>()
    self.trustStatementValidatorSpy = trustStatementValidatorSpy
    let credentialEncryptionContextGeneratorSpy = CredentialEncryptionContextGeneratorProtocolSpy()
    self.credentialEncryptionContextGeneratorSpy = credentialEncryptionContextGeneratorSpy
    let keyManagerSpy = KeyManagerProtocolSpy()
    self.keyManagerSpy = keyManagerSpy
    let fetchMetadataUseCaseSpy = FetchMetadataUseCaseProtocolSpy()
    self.fetchMetadataUseCaseSpy = fetchMetadataUseCaseSpy

    Container.shared.openID4VCIRepository.register { openID4VCIRepositorySpy }
    Container.shared.trustStatementValidator.register { trustStatementValidatorSpy }
    Container.shared.credentialEncryptionContextGenerator.register { credentialEncryptionContextGeneratorSpy }
    Container.shared.keyManager.register { keyManagerSpy }
    Container.shared.fetchMetadataUseCase.register { fetchMetadataUseCaseSpy }
  }

  private func success() {
    fetchMetadataUseCaseSpy.callAsFunctionForReturnValue = metadataJwsMock
    openID4VCIRepositorySpy.fetchCredentialWithDeferredCredentialRequestReturnValue = .credential([anyCredential])
    openID4VCIRepositorySpy.fetchOpenIdConfigurationFromReturnValue = .Mock.sample
    openID4VCIRepositorySpy.refreshAccessTokenFromRefreshTokenDpopKeyPairDpopNonceReturnValue = IssuanceAuthorization(accessToken: .Mock.sample)
    openID4VCIRepositorySpy.fetchNonceFromReturnValue = (nonce: .Mock.default, dpopNonce: Self.dpopNonce)
    keyManagerSpy.getKeyPairWithIdentifierAlgorithmQueryReturnValue = dpopKeyPairMock
    credentialEncryptionContextGeneratorSpy.callAsFunctionForReturnValue = credentialEncryptionContextMock
  }

}
