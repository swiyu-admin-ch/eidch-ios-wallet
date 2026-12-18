import FactoryKit
import XCTest
@testable import BITActivity
@testable import BITAnyCredentialFormat
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITJWT
@testable import BITNetworking
@testable import BITOpenID
@testable import BITSdJWT
@testable import BITTestingCore
@testable import BITVault

// MARK: - RefreshDeferredCredentialUseCaseTests

// swiftlint:disable implicitly_unwrapped_optional force_unwrapping

final class RefreshDeferredCredentialUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    Container.shared.reset()

    registerMocks()
    useCase = RefreshDeferredCredentialUseCase()
    createSuccessState()
  }

  func testExecute_generateCredentialAssertCount_success() async throws {
    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(fetchDeferredCredentialService.callAsFunctionForCallsCount, 1)
    XCTAssertEqual(mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyBindingsCallsCount, 1)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialCallsCount, 1)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 1)
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsCallsCount, 1)
    XCTAssertEqual(credentialRepository.markDeferredAsIssuedIdWithCallsCount, 1)
    XCTAssertEqual(checkAndUpdateCredentialStatusUseCase.callAsFunctionForCallsCount, 1)
  }

  func testExecute_generateCredentialAssertParameters_success() async throws {
    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(fetchDeferredCredentialService.callAsFunctionForReceivedDeferredCredential, mockDeferredCredential)

    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialReceivedAnyCredential?.raw, anyCredential.raw)

    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.credentialsWithKeyBinding.first?.credential.raw, anyCredential.raw)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.credentialsWithKeyBinding.first?.keyBinding, keyBindingMock)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawOcaBundle, rawOcaBundleMock)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawVcSchema, rawVcSchemaMock)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.metadataWrapper.metadataJws, metadataJwsMock)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.metadataWrapper.credentialConfigurationId, mockDeferredCredential.selectedConfigurationId)
    XCTAssertEqual(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.authentication,
      mockDeferredCredential.authentication)

    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsReceivedArguments?.issuerDid, anyCredential.issuer)
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsReceivedArguments?.metadataJws, metadataJwsMock)

    XCTAssertEqual(credentialRepository.markDeferredAsIssuedIdWithReceivedArguments?.issuedCredential.id, generatedCredential.id)
    XCTAssertEqual(credentialRepository.markDeferredAsIssuedIdWithReceivedArguments?.deferredCredentialId, mockDeferredCredential.id)

    XCTAssertEqual(checkAndUpdateCredentialStatusUseCase.callAsFunctionForReceivedCredential, repositoryCredential)
  }

  func testExecute_updateDeferredCredential_success() async throws {
    let refreshedAccessToken = AccessToken.Mock.sampleDPoP
    let refreshedAuthentication = CredentialAuthentication(
      accessToken: refreshedAccessToken.accessToken,
      tokenType: refreshedAccessToken.tokenType,
      refreshToken: refreshedAccessToken.refreshToken,
      dpopBinding: mockDeferredCredential.authentication.dpopBinding)
    credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReturnValue = DeferredCredential(
      id: mockDeferredCredential.id,
      transactionId: mockDeferredCredential.transactionId,
      createdAt: mockDeferredCredential.createdAt,
      progressionState: mockDeferredCredential.progressionState,
      format: mockDeferredCredential.format,
      issuerUrl: mockDeferredCredential.issuerUrl,
      selectedConfigurationId: mockDeferredCredential.selectedConfigurationId,
      issuerDisplays: mockDeferredCredential.issuerDisplays,
      displays: mockDeferredCredential.displays,
      pollingInterval: mockDeferredCredential.pollingInterval,
      keyBindings: mockDeferredCredential.keyBindings,
      polledAt: mockDeferredCredential.polledAt,
      authentication: refreshedAuthentication,
      media: mockDeferredCredential.media)

    fetchDeferredCredentialService.callAsFunctionForReturnValue = (
      metadataJwsMock,
      .deferred(
        DeferredCredentialContext(
          transactionId: mockDeferredCredential.transactionId,
          accessToken: refreshedAccessToken,
          endpoint: "https://mock_endpoint",
          format: mockDeferredCredential.format,
          interval: 1000)))

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(fetchDeferredCredentialService.callAsFunctionForCallsCount, 1)
    XCTAssertEqual(fetchVcMetadataUseCase.executeMetadataCallsCount, 1)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 1)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawOcaBundle, rawOcaBundleMock)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawVcSchema, rawVcSchemaMock)
    XCTAssertEqual(credentialRepository.updatePendingDeferredCallsCount, 1)
    XCTAssertEqual(credentialRepository.updatePendingDeferredReceivedCredential?.pollingInterval, 1000)
    XCTAssertEqual(credentialRepository.updatePendingDeferredReceivedCredential?.id, mockDeferredCredential.id)
    XCTAssertNotNil(credentialRepository.updatePendingDeferredReceivedCredential?.polledAt)
    XCTAssertEqual(
      credentialRepository.updatePendingDeferredReceivedCredential?.authentication.accessToken,
      refreshedAccessToken.accessToken)
    XCTAssertEqual(
      credentialRepository.updatePendingDeferredReceivedCredential?.authentication.refreshToken,
      refreshedAccessToken.refreshToken)
    XCTAssertEqual(
      credentialRepository.updatePendingDeferredReceivedCredential?.authentication.tokenType,
      .dpop)
    XCTAssertEqual(
      credentialRepository.updatePendingDeferredReceivedCredential?.authentication.dpopBinding,
      mockDeferredCredential.authentication.dpopBinding)
  }

  func testExecute_updateDeferredCredential_invalid() async throws {
    fetchDeferredCredentialService.callAsFunctionForReturnValue = (
      metadataJwsMock,
      .deferred(
        DeferredCredentialContext(
          transactionId: "invalidTransactionId",
          accessToken: AccessToken.Mock.sample,
          endpoint: "https://mock_endpoint",
          format: mockDeferredCredential.format,
          interval: 1000)))

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .invalid)
  }

  func testExecute_pendingAnswerCannotBeProcessed_staysInProgress() async throws {
    fetchDeferredCredentialService.callAsFunctionForReturnValue = (
      metadataJwsMock,
      .deferred(
        DeferredCredentialContext(
          transactionId: mockDeferredCredential.transactionId,
          accessToken: AccessToken.Mock.sample,
          endpoint: "https://mock_endpoint",
          format: mockDeferredCredential.format,
          interval: 1000)))
    fetchVcMetadataUseCase.executeMetadataThrowableError = TestingError.error

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updatePendingDeferredCallsCount, 0)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .inProgress)
  }

  func testExecute_batchCredential_mapsAndGeneratesCredential_success() async throws {
    let secondCredential = VcSdJWS.Mock.noKeyBinding
    let secondKeyBinding = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .software)
    var deferredCredential = mockDeferredCredential
    deferredCredential.keyBindings = [keyBindingMock, secondKeyBinding]

    fetchDeferredCredentialService.callAsFunctionForReturnValue = (
      metadataJwsMock,
      .credential([anyCredential, secondCredential]))
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyBindingsReturnValue = [
      CredentialWithKeyBinding(credential: anyCredential, keyBinding: keyBindingMock),
      CredentialWithKeyBinding(credential: secondCredential, keyBinding: secondKeyBinding),
    ]

    try await useCase.execute(for: deferredCredential)

    XCTAssertEqual(mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyBindingsCallsCount, 1)
    XCTAssertEqual(mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyBindingsReceivedArguments?.credentials.count, 2)
    XCTAssertEqual(mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyBindingsReceivedArguments?.keyBindings.count, 2)
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsCallsCount, 1)
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsReceivedArguments?.issuerDid, anyCredential.issuer)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 1)
    XCTAssertEqual(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.credentialsWithKeyBinding.count,
      2)
    XCTAssertEqual(credentialRepository.markDeferredAsIssuedIdWithCallsCount, 1)
  }

  func testExecute_batchCredential_secondCredentialIsNotVcSdJws_updatesCredentialWalletError() async throws {
    let secondCredential = MockAnyCredential()
    let secondKeyBinding = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .software)
    var deferredCredential = mockDeferredCredential
    deferredCredential.keyBindings = [keyBindingMock, secondKeyBinding]

    fetchDeferredCredentialService.callAsFunctionForReturnValue = (
      metadataJwsMock,
      .credential([anyCredential, secondCredential]))
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyBindingsReturnValue = [
      CredentialWithKeyBinding(credential: anyCredential, keyBinding: keyBindingMock),
      CredentialWithKeyBinding(credential: secondCredential, keyBinding: secondKeyBinding),
    ]

    try await useCase.execute(for: deferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .walletError)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialCallsCount, 0)
  }

  func testExecute_credentialWithoutKeyBindings_updatesCredentialWalletError() async throws {
    fetchDeferredCredentialService.callAsFunctionForReturnValue = (metadataJwsMock, .credential([anyCredential]))

    try await useCase.execute(for: DeferredCredential.Mock.sampleWithoutKeyBindings)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .walletError)
  }

  func testExecute_batchCredential_mapCredentialsToKeyBindingsThrows_updatesCredentialWalletError() async throws {
    let secondCredential: AnyCredential = VcSdJWS.Mock.noKeyBinding
    var deferredCredential = mockDeferredCredential
    deferredCredential.keyBindings = [keyBindingMock]

    fetchDeferredCredentialService.callAsFunctionForReturnValue = (
      metadataJwsMock,
      .credential([anyCredential, secondCredential]))
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyBindingsThrowableError = TestingError.error

    try await useCase.execute(for: deferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .walletError)
  }

  func testExecute_batchCredential_mapCredentialsToKeyBindingsReturnsEmpty_updatesCredentialWalletError() async throws {
    let secondCredential: AnyCredential = VcSdJWS.Mock.noKeyBinding
    var deferredCredential = mockDeferredCredential
    deferredCredential.keyBindings = [keyBindingMock]

    fetchDeferredCredentialService.callAsFunctionForReturnValue = (
      metadataJwsMock,
      .credential([anyCredential, secondCredential]))
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyBindingsReturnValue = []

    try await useCase.execute(for: deferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .walletError)
  }

  func testExecute_cannotRefreshCredential_success() async throws {
    try await useCase.execute(for: .Mock.sampleIncorrectInterval)

    XCTAssertEqual(fetchDeferredCredentialService.callAsFunctionForCallsCount, 0)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialCallsCount, 0)
    XCTAssertEqual(fetchVcMetadataUseCase.executeMetadataCallsCount, 0)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 0)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 0)
    XCTAssertEqual(credentialRepository.markDeferredAsIssuedIdWithCallsCount, 0)
  }

  func testExecute_deferredCredentialIsInvalid_doesNotRefresh() async throws {
    try await useCase.execute(for: .Mock.sampleInvalid)

    XCTAssertEqual(fetchDeferredCredentialService.callAsFunctionForCallsCount, 0)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialCallsCount, 0)
    XCTAssertEqual(fetchVcMetadataUseCase.executeMetadataCallsCount, 0)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 0)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 0)
    XCTAssertEqual(credentialRepository.markDeferredAsIssuedIdWithCallsCount, 0)
  }

  func testExecute_deferredCredentialHasNoSeclectedConfigurationId_walletError() async throws {
    try await useCase.execute(for: .Mock.sampleWithoutSelectedConfigurationId)

    XCTAssertEqual(fetchDeferredCredentialService.callAsFunctionForCallsCount, 1)
    XCTAssertEqual(credentialRepository.markDeferredAsIssuedIdWithCallsCount, 0)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .walletError)
  }

  func testExecute_metadataWrapperCreationFails_walletError() async throws {
    let invalidMetadata = try CredentialIssuerMetadata(
      credentialIssuer: Self.issuerUrl,
      identityTrustStatement: IdentityTrustStatementJWT.Mock.validSample,
      credentialEndpoint: "https://endpoint",
      credentialConfigurationsSupported: [:],
      display: nil,
      credentialRequestEncryption: .Mock.sample,
      credentialResponseEncryption: .Mock.sample,
      nonceEndpoint: XCTUnwrap(URL(string: "https://example.com/nonce")))
    let invalidMetadataJws = CredentialIssuerMetadataJWT.Mock.createJWS(from: invalidMetadata)

    fetchDeferredCredentialService.callAsFunctionForReturnValue = (invalidMetadataJws, .credential([anyCredential]))

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.markDeferredAsIssuedIdWithCallsCount, 0)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .walletError)
  }

  func testExecute_savingTheIssuedCredentialFails_walletError() async throws {
    credentialRepository.markDeferredAsIssuedIdWithThrowableError = TestingError.error

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .walletError)
  }

  func testExecute_fetchDeferredCredentialServiceThrowsInvalidCredential_throws() async throws {
    fetchDeferredCredentialService.callAsFunctionForThrowableError = OpenID4VCIRepositoryError.invalidCredential

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .invalid)
  }

  func testExecute_fetchDeferredCredentialServiceThrowsInvalidTransactionId_setStateToInvalid() async throws {
    fetchDeferredCredentialService.callAsFunctionForThrowableError = OpenID4VCIRepositoryError.invalidTransactionId("invalid_transaction_id")

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .invalid)
  }

  func testExecute_fetchDeferredCredentialServiceCannotReachTheIssuer_staysInProgress() async throws {
    for status in [NetworkErrorStatus.noConnection, .timeout] {
      credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments = nil
      fetchDeferredCredentialService.callAsFunctionForThrowableError = NetworkError(status: status)

      try await useCase.execute(for: mockDeferredCredential)

      XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .inProgress, "\(status)")
    }
  }

  func testExecute_fetchDeferredCredentialServiceThrowsIssuerHttpError_setStateToIssuanceFailed() async throws {
    fetchDeferredCredentialService.callAsFunctionForThrowableError = NetworkError(status: .serviceUnavailable)

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .issuanceFailed)
  }

  func testExecute_fetchDeferredCredentialServiceThrowsOtherIssuerError_setStateToIssuanceFailed() async throws {
    fetchDeferredCredentialService.callAsFunctionForThrowableError = OpenID4VCIRepositoryError.invalidCredentialRequest("invalid_credential_request")

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .issuanceFailed)
  }

  func testExecute_fetchDeferredCredentialServiceThrowsAnyException_setStateToIssuanceFailed() async throws {
    fetchDeferredCredentialService.callAsFunctionForThrowableError = TestingError.error

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .issuanceFailed)
  }

  func testExecute_credentialDidNotSameAsMetadata_walletError() async throws {
    actorIdentityValidator.validateIssuerDidMetadataJwsThrowableError = GovernanceError.unverifiedActor

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .walletError)
  }

  func testExecute_protectedIssuanceValidatorThrows_walletError() async throws {
    protectedIssuanceValidator.callAsFunctionIssuerDidVcSchemaIdMetadataWrapperThrowableError = TestingError.error

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateProgressionStateDeferredCredentialIdReceivedArguments?.state, .walletError)
  }

  func testExecute_checkAndUpdateCredentialStatusFailure() async throws {
    checkAndUpdateCredentialStatusUseCase.callAsFunctionForThrowableError = TestingError.error

    do {
      try await useCase.execute(for: mockDeferredCredential)
      XCTAssertTrue(true)
    } catch {
      XCTFail("Expected no exception")
    }
  }

  // MARK: Private

  private static let issuerUrl = URL(string: "https://issuer.domain.ch")!

  private var useCase: RefreshDeferredCredentialUseCase!

  private var credentialRepository: CredentialRepositoryProtocolSpy!
  private var fetchDeferredCredentialService: FetchDeferredCredentialServiceProtocolSpy!
  private var fetchVcMetadataUseCase: FetchVcMetadataUseCaseProtocolSpy!
  private var credentialGenerator: CredentialGeneratorProtocolSpy!
  private var checkAndUpdateCredentialStatusUseCase: CheckAndUpdateCredentialStatusUseCaseProtocolSpy!
  private var mapCredentialsToKeyBindingsUseCase: MapCredentialsToKeyBindingsUseCaseProtocolSpy!
  private var protectedIssuanceValidator: ProtectedIssuanceValidatorProtocolSpy!
  private var actorIdentityValidator: ActorIdentityValidatorProtocolSpy!

  private let mockDeferredCredential = DeferredCredential.Mock.sample
  private let keyBindingMock = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .software)

  private let rawVcSchemaMock = Data("rawVcSchema".utf8)
  private let rawOcaBundleMock = Data("rawOcaBundle".utf8)
  private let generatedCredential: VerifiableCredential = .Mock.sample
  private let repositoryCredential: VerifiableCredential = .Mock.sampleWithoutKeyBinding
  private let anyCredential = VcSdJWS.Mock.sample
  private let metadataJwsMock = CredentialIssuerMetadataJWT.Mock.sample
  private let updatedCredential: VerifiableCredential = .Mock.sampleDisplaysEmpty

  private func registerMocks() {
    let fetchDeferredCredentialService = FetchDeferredCredentialServiceProtocolSpy()
    self.fetchDeferredCredentialService = fetchDeferredCredentialService
    let fetchVcMetadataUseCase = FetchVcMetadataUseCaseProtocolSpy()
    self.fetchVcMetadataUseCase = fetchVcMetadataUseCase
    let credentialGenerator = CredentialGeneratorProtocolSpy()
    self.credentialGenerator = credentialGenerator
    let credentialRepository = CredentialRepositoryProtocolSpy()
    self.credentialRepository = credentialRepository
    let checkAndUpdateCredentialStatusUseCase = CheckAndUpdateCredentialStatusUseCaseProtocolSpy()
    self.checkAndUpdateCredentialStatusUseCase = checkAndUpdateCredentialStatusUseCase
    let mapCredentialsToKeyBindingsUseCase = MapCredentialsToKeyBindingsUseCaseProtocolSpy()
    self.mapCredentialsToKeyBindingsUseCase = mapCredentialsToKeyBindingsUseCase
    let protectedIssuanceValidator = ProtectedIssuanceValidatorProtocolSpy()
    self.protectedIssuanceValidator = protectedIssuanceValidator
    let actorIdentityValidator = ActorIdentityValidatorProtocolSpy()
    self.actorIdentityValidator = actorIdentityValidator

    Container.shared.fetchDeferredCredentialService.register { fetchDeferredCredentialService }
    Container.shared.fetchVcMetadataUseCase.register { fetchVcMetadataUseCase }
    Container.shared.credentialGenerator.register { credentialGenerator }
    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.checkAndUpdateCredentialStatusUseCase.register { checkAndUpdateCredentialStatusUseCase }
    Container.shared.mapCredentialsToKeyBindingsUseCase.register { mapCredentialsToKeyBindingsUseCase }
    Container.shared.protectedIssuanceValidator.register { protectedIssuanceValidator }
    Container.shared.actorIdentityValidator.register { actorIdentityValidator }
    Container.shared.trustEnvironmentDidRegex.register { #/^did:example:123$/# }
  }

  private func createSuccessState() {
    fetchDeferredCredentialService.callAsFunctionForReturnValue = (metadataJwsMock, .credential([anyCredential]))
    fetchVcMetadataUseCase.executeAnyCredentialReturnValue = (rawVcSchemaMock, rawOcaBundleMock)
    fetchVcMetadataUseCase.executeMetadataReturnValue = (rawVcSchemaMock, rawOcaBundleMock)
    credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReturnValue = generatedCredential
    credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReturnValue = mockDeferredCredential
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyBindingsReturnValue = [CredentialWithKeyBinding(credential: anyCredential, keyBinding: keyBindingMock)]
    credentialRepository.markDeferredAsIssuedIdWithReturnValue = repositoryCredential
    checkAndUpdateCredentialStatusUseCase.callAsFunctionForReturnValue = updatedCredential
  }
}
