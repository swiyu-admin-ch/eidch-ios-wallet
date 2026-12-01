import FactoryKit
import XCTest
@testable import BITAnyCredentialFormat
@testable import BITAppAttestation
@testable import BITAppAuth
@testable import BITCrypto
@testable import BITJWT
@testable import BITLocalAuthentication
@testable import BITNetworking
@testable import BITOpenID
@testable import BITTestingCore
@testable import BITVault

// swiftlint:disable implicitly_unwrapped_optional force_unwrapping

final class FetchAnyVerifiableCredentialUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    Container.shared.reset()
    registerMocks()
    success()

    useCase = FetchAnyVerifiableCredentialUseCase()
  }

  func testExecute_validArguments_createsValidContextAndFetches() async throws {
    mockAnyCredential.raw = UUID().uuidString

    let execution = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: nil)

    if case .credential(let credentials) = execution.credentials {
      XCTAssertEqual(credentials.count, 1)
      XCTAssertEqual(mockAnyCredential.raw, credentials.first?.raw)
    }
    XCTAssertEqual(execution.authorization.accessToken.accessToken, mockAccessToken.accessToken)
    XCTAssertEqual(execution.authorization.accessToken.tokenType, .bearer)
    XCTAssertEqual(execution.authorization.accessToken.refreshToken, mockAccessToken.refreshToken)
    XCTAssertEqual(execution.authorization.dpopKeyPair?.identifier, issuanceDPoPKeyRepository.createIsHardwareBoundReturnValue?.identifier)

    XCTAssertEqual(repository.fetchOpenIdConfigurationFromCallsCount, 1)
    XCTAssertEqual(issuanceDPoPKeyRepository.createIsHardwareBoundCallsCount, 1)
    XCTAssertEqual(issuanceDPoPKeyRepository.createIsHardwareBoundReceivedIsHardwareBound, true)
    XCTAssertEqual(repository.fetchNonceFromCallsCount, 2)
    XCTAssertEqual(repository.fetchNonceFromReceivedUrl, mockMetadataWrapper.credentialIssuerMetadata.nonceEndpoint)
    XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSCallsCount, 1)
    XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.url, mockOpenIdConfiguration.tokenEndpoint)
    XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopKeyPair?.identifier, issuanceDPoPKeyRepository.createIsHardwareBoundReturnValue?.identifier)
    XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopNonce, Self.mockTokenRequestDPoPNonce)
    XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopKeyAttestationJWS, mockKeyAttestation.rawJWS)
    XCTAssertEqual(clientAttestationRepository.getUsingCallsCount, 1)
    XCTAssertEqual(attestationServiceRepository.fetchKeyAttestationBodyClientAttestationCallsCount, 1)

    guard let receivedContext = spyFetchCredentialVcSdJwtUseCase.executeForReceivedContext else {
      XCTFail("receivedContext must not be nil")
      return
    }

    XCTAssertEqual(credentialEncryptionContextGeneratorSpy.callAsFunctionForCallsCount, 1)
    XCTAssertEqual(receivedContext.format, mockMetadataWrapper.selectedCredential.format)
    XCTAssertEqual(
      receivedContext.selectedCredential as? CredentialIssuerMetadata.VcSdJwtCredentialConfigurationSupported,
      mockMetadataWrapper.selectedCredential as? CredentialIssuerMetadata.VcSdJwtCredentialConfigurationSupported)
    XCTAssertEqual(receivedContext.credentialIssuer, mockMetadataWrapper.credentialIssuerMetadata.credentialIssuer)
    XCTAssertEqual(receivedContext.holderBindings, mockHolderBindings)
    XCTAssertEqual(receivedContext.dpopKeyPair?.identifier, issuanceDPoPKeyRepository.createIsHardwareBoundReturnValue?.identifier)
    XCTAssertEqual(receivedContext.accessToken, mockAccessToken)
    XCTAssertEqual(receivedContext.nonce, mockNonce)
    XCTAssertEqual(receivedContext.dpopNonce, Self.mockCredentialRequestDPoPNonce)
    XCTAssertEqual(receivedContext.credentialEndpoint.absoluteString, mockMetadataWrapper.credentialIssuerMetadata.credentialEndpoint)
    XCTAssertEqual(receivedContext.credentialEncryptionContext, mockCredentialEncryptionContext)
    XCTAssertEqual(receivedContext.deferredCredentialEndpoint, mockMetadataWrapper.credentialIssuerMetadata.deferredCredentialEndpoint)

    XCTAssertEqual(spyFetchCredentialVcSdJwtUseCase.executeForCallsCount, 1)
  }

  func testExecute_metadataInvalidEndpoint_throws() async throws {
    try await testCredentialEndpointInvalid(endpoint: "")
    try await testCredentialEndpointInvalid(endpoint: "1234")
    try await testCredentialEndpointInvalid(endpoint: "abc/cde")
  }

  func testExecute_fetchOpenIDConfigurationThrows_throws() async {
    repository.fetchOpenIdConfigurationFromThrowableError = TestingError.error

    do {
      _ = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: [], transactionCode: nil)
      XCTFail("Expected an error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testExecute_fetchAccessTokenThrowsInvalidGrant_throws() async {
    repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSThrowableError = OpenID4VCIRepositoryError.invalidGrant("invalid_grant")

    do {
      _ = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: nil)
      XCTFail("An error was expected")
    } catch FetchAnyVerifiableCredentialError.expiredInvitation {
      XCTAssertEqual(repository.fetchOpenIdConfigurationFromCallsCount, 1)
      XCTAssertEqual(repository.fetchNonceFromCallsCount, 1)
      XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSCallsCount, 1)
      XCTAssertEqual(repository.fetchCredentialWithCredentialRequestCallsCount, 0)
      XCTAssertEqual(repository.fetchIssuerPublicKeyInfoFromCallsCount, 0)
      XCTAssertEqual(spyFetchCredentialVcSdJwtUseCase.executeForCallsCount, 0)
    } catch {
      XCTFail("Not the expected error")
    }
  }

  func testExecute_withTransactionCode_sendsTransactionCodeInTokenRequest() async throws {
    _ = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: "493536")

    XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.preAuthorizedCode, mockCredentialOffer.preAuthorizedCode)
    XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.transactionCode, "493536")
  }

  func testExecute_withoutTransactionCode_sendsNoTransactionCodeInTokenRequest() async throws {
    _ = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: nil)

    XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSCallsCount, 1)
    XCTAssertNil(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.transactionCode)
  }

  func testExecute_fetchAccessTokenThrowsInvalidTransactionCode_rethrowsAndDeletesDPoPKey() async {
    repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSThrowableError = OpenID4VCIRepositoryError.invalidTransactionCode("invalid_tx_code")

    do {
      _ = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: "000000")
      XCTFail("An error was expected")
    } catch OpenID4VCIRepositoryError.invalidTransactionCode {
      XCTAssertEqual(issuanceDPoPKeyRepository.deleteCallsCount, 1)
      XCTAssertEqual(repository.fetchCredentialWithCredentialRequestCallsCount, 0)
      XCTAssertEqual(spyFetchCredentialVcSdJwtUseCase.executeForCallsCount, 0)
    } catch {
      XCTFail("Not the expected error")
    }
  }

  func testExecute_tokenRequestNonceFetchThrows_fallsBackToRequestWithoutDPoPNonce() async throws {
    var fetchNonceCallCount = 0
    repository.fetchNonceFromClosure = { _ in
      fetchNonceCallCount += 1
      if fetchNonceCallCount == 1 {
        throw NetworkError(status: .serviceUnavailable)
      }
      return (self.mockNonce, Self.mockCredentialRequestDPoPNonce)
    }

    let execution = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: nil)

    XCTAssertEqual(repository.fetchNonceFromCallsCount, 2)
    XCTAssertNil(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopNonce)
    XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopKeyAttestationJWS, mockKeyAttestation.rawJWS)
    XCTAssertEqual(spyFetchCredentialVcSdJwtUseCase.executeForReceivedContext?.dpopNonce, Self.mockCredentialRequestDPoPNonce)
    XCTAssertEqual(execution.authorization.dpopKeyPair?.identifier, issuanceDPoPKeyRepository.createIsHardwareBoundReturnValue?.identifier)
  }

  func testExecute_credentialRequestNonceFetchThrows_throws() async {
    var fetchNonceCallCount = 0
    repository.fetchNonceFromClosure = { _ in
      fetchNonceCallCount += 1
      if fetchNonceCallCount == 2 {
        throw NetworkError(status: .notFound)
      }
      return (self.mockNonce, Self.mockTokenRequestDPoPNonce)
    }

    do {
      _ = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: nil)
      XCTFail("An error was expected")
    } catch {
      guard error as? NetworkError != nil else { return XCTFail("Expected a NetworkError") }
      XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSCallsCount, 1)
      XCTAssertEqual(repository.fetchCredentialWithCredentialRequestCallsCount, 0)
      XCTAssertEqual(repository.fetchIssuerPublicKeyInfoFromCallsCount, 0)
      XCTAssertEqual(spyFetchCredentialVcSdJwtUseCase.executeForCallsCount, 0)
    }
  }

  func testExecute_fetchCredentialThrows_deletesIssuanceDPoPKey() async {
    spyFetchCredentialVcSdJwtUseCase.executeForThrowableError = TestingError.error

    do {
      _ = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: nil)
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
      XCTAssertEqual(issuanceDPoPKeyRepository.deleteCallsCount, 1)
      XCTAssertEqual(
        issuanceDPoPKeyRepository.deleteReceivedKeyPair?.identifier,
        issuanceDPoPKeyRepository.createIsHardwareBoundReturnValue?.identifier)
    }
  }

  func testExecute_openIdConfigurationWithoutDPoP_doesNotCreateIssuanceDPoPKey() async throws {
    repository.fetchOpenIdConfigurationFromReturnValue = try makeOpenIdConfiguration(dpopSigningAlgValuesSupported: nil)
    repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReturnValue = IssuanceAuthorization(accessToken: mockAccessToken)

    let execution = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: nil)

    XCTAssertEqual(issuanceDPoPKeyRepository.createIsHardwareBoundCallsCount, 0)
    XCTAssertEqual(repository.fetchNonceFromCallsCount, 1)
    XCTAssertNil(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopKeyPair)
    XCTAssertNil(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopNonce)
    XCTAssertNil(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopKeyAttestationJWS)
    XCTAssertNil(execution.authorization.dpopKeyPair)
    XCTAssertEqual(clientAttestationRepository.getUsingCallsCount, 0)
  }

  func testExecute_openIdConfigurationWithoutDPoP_withDisabledClientAttestationRepository_fetchesCredential() async throws {
    repository.fetchOpenIdConfigurationFromReturnValue = try makeOpenIdConfiguration(dpopSigningAlgValuesSupported: nil)
    repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReturnValue = IssuanceAuthorization(accessToken: mockAccessToken)
    Container.shared.clientAttestationRepository.register { DisabledClientAttestationRepository() }
    useCase = FetchAnyVerifiableCredentialUseCase()

    let execution = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: nil)

    XCTAssertNil(execution.authorization.dpopKeyPair)
    XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSCallsCount, 1)
    XCTAssertNil(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopKeyAttestationJWS)
    XCTAssertEqual(attestationServiceRepository.fetchKeyAttestationBodyClientAttestationCallsCount, 0)
    XCTAssertEqual(spyFetchCredentialVcSdJwtUseCase.executeForCallsCount, 1)
  }

  func testExecute_openIdConfigurationWithoutSupportedDPoPAlgorithm_doesNotCreateIssuanceDPoPKey() async throws {
    repository.fetchOpenIdConfigurationFromReturnValue = try makeOpenIdConfiguration(dpopSigningAlgValuesSupported: [JWTAlgorithm.ES384.rawValue])
    repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReturnValue = IssuanceAuthorization(accessToken: mockAccessToken)

    let execution = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: nil)

    XCTAssertEqual(issuanceDPoPKeyRepository.createIsHardwareBoundCallsCount, 0)
    XCTAssertEqual(repository.fetchNonceFromCallsCount, 1)
    XCTAssertNil(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopKeyPair)
    XCTAssertNil(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopNonce)
    XCTAssertNil(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopKeyAttestationJWS)
    XCTAssertNil(execution.authorization.dpopKeyPair)
    XCTAssertEqual(clientAttestationRepository.getUsingCallsCount, 0)
  }

  func testExecute_openIdConfigurationWithInjectedSupportedDPoPAlgorithm_createsIssuanceDPoPKey() async throws {
    Container.shared.supportedDPoPSigningAlgorithms.register { [.ES256] }
    repository.fetchOpenIdConfigurationFromReturnValue = try makeOpenIdConfiguration(dpopSigningAlgValuesSupported: [JWTAlgorithm.ES256.rawValue])

    let execution = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: nil)

    XCTAssertEqual(issuanceDPoPKeyRepository.createIsHardwareBoundCallsCount, 1)
    XCTAssertEqual(repository.fetchNonceFromCallsCount, 2)
    XCTAssertEqual(
      repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReceivedArguments?.dpopKeyPair?.identifier,
      issuanceDPoPKeyRepository.createIsHardwareBoundReturnValue?.identifier)
    XCTAssertEqual(execution.authorization.dpopKeyPair?.identifier, issuanceDPoPKeyRepository.createIsHardwareBoundReturnValue?.identifier)
  }

  func testExecute_mixedHolderBindings_createsHardwareBoundIssuanceDPoPKey() async throws {
    let holderBindings = [
      HolderBinding(keyPair: VaultKeyPair.Mock.ES256SavePermanently(id: UUID()), keyAttestationJWS: nil),
      HolderBinding(keyPair: VaultKeyPair.Mock.ES256, keyAttestationJWS: "attestationJWS"),
    ]

    _ = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: holderBindings, transactionCode: nil)

    XCTAssertEqual(issuanceDPoPKeyRepository.createIsHardwareBoundCallsCount, 1)
    XCTAssertEqual(issuanceDPoPKeyRepository.createIsHardwareBoundReceivedIsHardwareBound, true)
  }

  func testExecute_hardwareBoundDPoP_withDisabledClientAttestationRepository_throwsServiceDeactivated() async throws {
    Container.shared.clientAttestationRepository.register { DisabledClientAttestationRepository() }
    useCase = FetchAnyVerifiableCredentialUseCase()

    do {
      _ = try await useCase(from: mockCredentialOffer, metadataWrapper: mockMetadataWrapper, holderBindings: mockHolderBindings, transactionCode: nil)
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? AttestationServiceRepositoryError, .serviceDeactivated)
      XCTAssertEqual(attestationServiceRepository.fetchKeyAttestationBodyClientAttestationCallsCount, 0)
      XCTAssertEqual(spyFetchCredentialVcSdJwtUseCase.executeForCallsCount, 0)
      XCTAssertEqual(issuanceDPoPKeyRepository.deleteCallsCount, 1)
    }
  }

  // MARK: Private

  private static let mockTokenRequestDPoPNonce = "dpop-nonce-token"
  private static let mockCredentialRequestDPoPNonce = "dpop-nonce-credential"

  private let mockHolderBindings = HolderBinding.Mock.attestedHardwareKey
  private let mockAnyCredential = AnyCredentialSpy()
  private let mockOpenIdConfiguration = OpenIdConfiguration.Mock.sample
  private let mockMetadata = CredentialIssuerMetadata.Mock.sample
  private let mockMetadataWrapper = CredentialIssuerMetadataWrapper.Mock.sample
  private let mockCredentialOffer = CredentialOffer.Mock.sample
  private let mockAccessToken = AccessToken.Mock.sample
  private let mockNonce = Nonce.Mock.default
  private let mockKeyAttestation = KeyAttestationJWT.Mock.sample
  private let mockClientAttestation = ClientAttestationJWT.Mock.sample
  private let mockCredentialEncryptionContext = CredentialEncryptionContext(
    issuerPublicKey: JWK.Mock.build(alg: KeyManagementAlgorithm.ECDH_ES.rawValue),
    credentialRequestEncryptionAlgorithm: .A256GCM,
    credentialRequestEncryptionZipValue: .deflate,
    responseKeyPair: VaultKeyPair.Mock.ES256,
    credentialResponseEncryptionAlgorithm: .A256GCM,
    credentialResponseEncryptionZipValue: .deflate)

  private var repository = OpenID4VCIRepositoryProtocolSpy()
  private var issuanceDPoPKeyRepository: IssuanceDPoPKeyRepositoryProtocolSpy!
  private var attestationServiceRepository: AttestationServiceRepositoryProtocolSpy!
  private var clientAttestationRepository: ClientAttestationRepositoryProtocolSpy!
  private var keyAttestationValidator: KeyAttestationValidatorProtocolSpy!
  private var userSession: SessionSpy!
  private var mockContext = LAContextProtocolSpy()

  private let mockVcSdJwtCredential = AnyCredentialSpy()
  private var mockDispatcher: [CredentialFormat: FetchAnyCredentialUseCaseProtocol]!
  private var spyFetchCredentialVcSdJwtUseCase: FetchAnyCredentialUseCaseProtocolSpy!
  private var credentialEncryptionContextGeneratorSpy: CredentialEncryptionContextGeneratorProtocolSpy!
  private var nonceResponses: [(nonce: Nonce, dpopNonce: String?)]!

  private var useCase = FetchAnyVerifiableCredentialUseCase()

  private func registerMocks() {
    let repository = OpenID4VCIRepositoryProtocolSpy()
    self.repository = repository
    let issuanceDPoPKeyRepository = IssuanceDPoPKeyRepositoryProtocolSpy()
    self.issuanceDPoPKeyRepository = issuanceDPoPKeyRepository
    let attestationServiceRepository = AttestationServiceRepositoryProtocolSpy()
    self.attestationServiceRepository = attestationServiceRepository
    let clientAttestationRepository = ClientAttestationRepositoryProtocolSpy()
    self.clientAttestationRepository = clientAttestationRepository
    let keyAttestationValidator = KeyAttestationValidatorProtocolSpy()
    self.keyAttestationValidator = keyAttestationValidator
    let userSession = SessionSpy()
    self.userSession = userSession
    spyFetchCredentialVcSdJwtUseCase = FetchAnyCredentialUseCaseProtocolSpy()
    let credentialEncryptionContextGeneratorSpy = CredentialEncryptionContextGeneratorProtocolSpy()
    self.credentialEncryptionContextGeneratorSpy = credentialEncryptionContextGeneratorSpy
    let mockDispatcher: [CredentialFormat: FetchAnyCredentialUseCaseProtocol] = [.vcSdJwt: spyFetchCredentialVcSdJwtUseCase]
    self.mockDispatcher = mockDispatcher
    nonceResponses = []

    Container.shared.anyFetchCredentialDispatcher.register { mockDispatcher }
    Container.shared.openID4VCIRepository.register { repository }
    Container.shared.issuanceDPoPKeyRepository.register { issuanceDPoPKeyRepository }
    Container.shared.attestationServiceRepository.register { attestationServiceRepository }
    Container.shared.clientAttestationRepository.register { clientAttestationRepository }
    Container.shared.keyAttestationValidator.register { keyAttestationValidator }
    Container.shared.userSession.register { userSession }
    Container.shared.credentialEncryptionContextGenerator.register { credentialEncryptionContextGeneratorSpy }
    Container.shared.supportedDPoPSigningAlgorithms.register { [.ES256] }
  }

  private func success() {
    spyFetchCredentialVcSdJwtUseCase.executeForReturnValue = .credential([mockAnyCredential])
    credentialEncryptionContextGeneratorSpy.callAsFunctionForReturnValue = mockCredentialEncryptionContext
    repository.fetchOpenIdConfigurationFromReturnValue = mockOpenIdConfiguration
    issuanceDPoPKeyRepository.createIsHardwareBoundReturnValue = VaultKeyPair.Mock.ES256
    repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSReturnValue = IssuanceAuthorization(
      accessToken: mockAccessToken,
      dpopKeyPair: issuanceDPoPKeyRepository.createIsHardwareBoundReturnValue)
    attestationServiceRepository.fetchKeyAttestationBodyClientAttestationReturnValue = mockKeyAttestation
    clientAttestationRepository.getUsingReturnValue = mockClientAttestation
    keyAttestationValidator.callAsFunctionKeyPairWithReturnValue = true
    userSession.context = mockContext
    nonceResponses = [
      (mockNonce, Self.mockTokenRequestDPoPNonce),
      (mockNonce, Self.mockCredentialRequestDPoPNonce),
    ]
    repository.fetchNonceFromClosure = { _ in self.nonceResponses.removeFirst() }
  }

  private func testCredentialEndpointInvalid(endpoint: String) async throws {
    let metadata = CredentialIssuerMetadata(
      credentialIssuer: mockMetadata.credentialIssuer,
      identityTrustStatement: IdentityTrustStatementJWT.Mock.validSample,
      credentialEndpoint: endpoint,
      credentialConfigurationsSupported: mockMetadata.credentialConfigurationsSupported,
      display: mockMetadata.display,
      credentialRequestEncryption: .Mock.sample,
      credentialResponseEncryption: .Mock.sample,
      nonceEndpoint: URL(string: "https://example.com/nonce")!)
    let metadataJws = CredentialIssuerMetadataJWT.Mock.createJWS(from: metadata)
    let metadataWrapper = try CredentialIssuerMetadataWrapper(credentialConfigurationId: mockCredentialOffer.credentialConfigurationIds[0], metadataJws: metadataJws)
    do {
      _ = try await useCase(from: mockCredentialOffer, metadataWrapper: metadataWrapper, holderBindings: [], transactionCode: nil)
      XCTFail("Expected a `FetchAnyVerifiableCredentialError.credentialEndpointCreationError`")
    } catch FetchAnyVerifiableCredentialError.credentialEndpointCreationError {
      XCTAssertEqual(repository.fetchOpenIdConfigurationFromCallsCount, 0)
      XCTAssertEqual(repository.fetchCredentialWithCredentialRequestCallsCount, 0)
      XCTAssertEqual(repository.fetchIssuerPublicKeyInfoFromCallsCount, 0)
      XCTAssertEqual(repository.fetchAccessTokenFromPreAuthorizedCodeTransactionCodeDpopKeyPairDpopNonceDpopKeyAttestationJWSCallsCount, 0)
      XCTAssertEqual(repository.fetchNonceFromCallsCount, 0)
      XCTAssertEqual(spyFetchCredentialVcSdJwtUseCase.executeForCallsCount, 0)
    } catch {
      XCTFail("Expected a `FetchAnyVerifiableCredentialError.credentialEndpointCreationError` but got \(error.localizedDescription)")
    }
  }

  private func makeOpenIdConfiguration(dpopSigningAlgValuesSupported: [String]?) throws -> OpenIdConfiguration {
    var openIdConfigurationObject = try XCTUnwrap(
      JSONSerialization.jsonObject(with: OpenIdConfiguration.Mock.sampleData) as? [String: Any])
    openIdConfigurationObject["dpop_signing_alg_values_supported"] = dpopSigningAlgValuesSupported

    let openIdConfigurationData = try JSONSerialization.data(withJSONObject: openIdConfigurationObject)
    return try JSONDecoder().decode(OpenIdConfiguration.self, from: openIdConfigurationData)
  }

}
