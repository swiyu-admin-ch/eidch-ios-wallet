import FactoryKit
import XCTest
@testable import BITActivity
@testable import BITAnyCredentialFormat
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITJWT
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
    let validateCallsCount = await jwsSignatureValidatorMock.validateCallsCount
    XCTAssertEqual(validateCallsCount, 1)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialCallsCount, 1)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 1)
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsCallsCount, 1)
    XCTAssertEqual(credentialRepository.createVerifiableCredentialCallsCount, 1)
    XCTAssertEqual(credentialRepository.deleteDeleteKeyPairsCallsCount, 1)
    XCTAssertEqual(checkAndUpdateCredentialStatusUseCase.callAsFunctionForCallsCount, 1)
  }

  func testExecute_generateCredentialAssertParameters_success() async throws {
    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(fetchDeferredCredentialService.callAsFunctionForReceivedDeferredCredential, mockDeferredCredential)
    let validateReceivedJws = await jwsSignatureValidatorMock.validateReceivedJws
    XCTAssertEqual(validateReceivedJws as? VcSdJWS, anyCredential)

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

    XCTAssertEqual(credentialRepository.createVerifiableCredentialReceivedVerifiableCredential?.id, generatedCredential.id)
    XCTAssertEqual(credentialRepository.deleteDeleteKeyPairsReceivedArguments?.id, mockDeferredCredential.id)
    XCTAssertEqual(credentialRepository.deleteDeleteKeyPairsReceivedArguments?.deleteKeyPairs, false)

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
      endpoint: mockDeferredCredential.endpoint,
      format: mockDeferredCredential.format,
      issuerUrl: mockDeferredCredential.issuerUrl,
      selectedConfigurationId: mockDeferredCredential.selectedConfigurationId,
      issuerDisplays: mockDeferredCredential.issuerDisplays,
      displays: mockDeferredCredential.displays,
      pollingInterval: mockDeferredCredential.pollingInterval,
      keyBindings: mockDeferredCredential.keyBindings,
      rawCredentialData: mockDeferredCredential.rawCredentialData,
      polledAt: mockDeferredCredential.polledAt,
      authentication: refreshedAuthentication)

    fetchDeferredCredentialService.callAsFunctionForReturnValue = (
      metadataJwsMock,
      .deferred(
        DeferredCredentialContext(
          transactionId: mockDeferredCredential.transactionId,
          accessToken: refreshedAccessToken,
          endpoint: mockDeferredCredential.endpoint,
          format: mockDeferredCredential.format,
          interval: 1000)))

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(fetchDeferredCredentialService.callAsFunctionForCallsCount, 1)
    XCTAssertEqual(fetchVcMetadataUseCase.executeMetadataCallsCount, 1)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 1)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawOcaBundle, rawOcaBundleMock)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawVcSchema, rawVcSchemaMock)
    XCTAssertEqual(credentialRepository.updateDeferredCredentialCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.pollingInterval, 1000)
    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.id, mockDeferredCredential.id)
    XCTAssertNotNil(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.polledAt)
    XCTAssertEqual(
      credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.authentication.accessToken,
      refreshedAccessToken.accessToken)
    XCTAssertEqual(
      credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.authentication.refreshToken,
      refreshedAccessToken.refreshToken)
    XCTAssertEqual(
      credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.authentication.tokenType,
      .dpop)
    XCTAssertEqual(
      credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.authentication.dpopBinding,
      mockDeferredCredential.authentication.dpopBinding)
  }

  func testExecute_updateDeferredCredential_invalid() async throws {
    fetchDeferredCredentialService.callAsFunctionForReturnValue = (
      metadataJwsMock,
      .deferred(
        DeferredCredentialContext(
          transactionId: "invalidTransactionId",
          accessToken: AccessToken.Mock.sample,
          endpoint: mockDeferredCredential.endpoint,
          format: mockDeferredCredential.format,
          interval: 1000)))

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateDeferredCredentialCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.progressionState, .invalid)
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
    let validateCallsCount = await jwsSignatureValidatorMock.validateCallsCount
    XCTAssertEqual(validateCallsCount, 2)
    let validatedCredentials = await jwsSignatureValidatorMock.validateReceivedInvocations
    XCTAssertEqual(Set(validatedCredentials.map(\.rawJWS)), Set([anyCredential.rawJWS, secondCredential.rawJWS]))
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsCallsCount, 1)
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsReceivedArguments?.issuerDid, anyCredential.issuer)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 1)
    XCTAssertEqual(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.credentialsWithKeyBinding.count,
      2)
    XCTAssertEqual(credentialRepository.createVerifiableCredentialCallsCount, 1)
    XCTAssertEqual(credentialRepository.deleteDeleteKeyPairsCallsCount, 1)
    XCTAssertEqual(credentialRepository.deleteDeleteKeyPairsReceivedArguments?.deleteKeyPairs, false)
  }

  func testExecute_batchCredential_signatureInvalid_updatesCredentialIssuanceFailed() async throws {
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
    jwsSignatureValidatorMock.validateClosure = { credential in
      if credential.rawJWS == secondCredential.rawJWS {
        throw JWSSignatureValidatorError.invalidSignature
      }
    }

    try await useCase.execute(for: deferredCredential)

    let validateCallsCount = await jwsSignatureValidatorMock.validateCallsCount
    XCTAssertEqual(validateCallsCount, 2)
    XCTAssertEqual(credentialRepository.updateDeferredCredentialCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.progressionState, .issuanceFailed)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialCallsCount, 0)
  }

  func testExecute_batchCredential_secondCredentialIsNotVcSdJws_updatesCredentialIssuanceFailed() async throws {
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

    XCTAssertEqual(credentialRepository.updateDeferredCredentialCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.progressionState, .issuanceFailed)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialCallsCount, 0)
  }

  func testExecute_credentialWithoutKeyBindings_updatesCredentialIssuanceFailed() async throws {
    fetchDeferredCredentialService.callAsFunctionForReturnValue = (metadataJwsMock, .credential([anyCredential]))

    try await useCase.execute(for: DeferredCredential.Mock.sampleWithoutKeyBindings)
    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.progressionState, .issuanceFailed)
  }

  func testExecute_batchCredential_mapCredentialsToKeyBindingsThrows_updatesCredentialIssuanceFailed() async throws {
    let secondCredential: AnyCredential = VcSdJWS.Mock.noKeyBinding
    var deferredCredential = mockDeferredCredential
    deferredCredential.keyBindings = [keyBindingMock]

    fetchDeferredCredentialService.callAsFunctionForReturnValue = (
      metadataJwsMock,
      .credential([anyCredential, secondCredential]))
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyBindingsThrowableError = TestingError.error

    try await useCase.execute(for: deferredCredential)

    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.progressionState, .issuanceFailed)
  }

  func testExecute_batchCredential_mapCredentialsToKeyBindingsReturnsEmpty_updatesCredentialIssuanceFailed() async throws {
    let secondCredential: AnyCredential = VcSdJWS.Mock.noKeyBinding
    var deferredCredential = mockDeferredCredential
    deferredCredential.keyBindings = [keyBindingMock]

    fetchDeferredCredentialService.callAsFunctionForReturnValue = (
      metadataJwsMock,
      .credential([anyCredential, secondCredential]))
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyBindingsReturnValue = []

    try await useCase.execute(for: deferredCredential)

    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.progressionState, .issuanceFailed)
  }

  func testExecute_cannotRefreshCredential_success() async throws {
    try await useCase.execute(for: .Mock.sampleIncorrectInterval)

    XCTAssertEqual(fetchDeferredCredentialService.callAsFunctionForCallsCount, 0)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialCallsCount, 0)
    XCTAssertEqual(fetchVcMetadataUseCase.executeMetadataCallsCount, 0)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 0)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 0)
    XCTAssertEqual(credentialRepository.createVerifiableCredentialCallsCount, 0)
    XCTAssertEqual(credentialRepository.deleteDeleteKeyPairsCallsCount, 0)
  }

  func testExecute_deferredCredentialIsInvalid_doesNotRefresh() async throws {
    try await useCase.execute(for: .Mock.sampleInvalid)

    XCTAssertEqual(fetchDeferredCredentialService.callAsFunctionForCallsCount, 0)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialCallsCount, 0)
    XCTAssertEqual(fetchVcMetadataUseCase.executeMetadataCallsCount, 0)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 0)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 0)
    XCTAssertEqual(credentialRepository.createVerifiableCredentialCallsCount, 0)
    XCTAssertEqual(credentialRepository.deleteDeleteKeyPairsCallsCount, 0)
  }

  func testExecute_deferredCredentialHasNoSeclectedConfigurationId_throws() async throws {
    do {
      try await useCase.execute(for: .Mock.sampleWithoutSelectedConfigurationId)
    } catch {
      XCTAssertEqual(error as? RefreshDeferredCredentialUseCaseError, .invalidConfigurationId)
      XCTAssertEqual(fetchDeferredCredentialService.callAsFunctionForCallsCount, 1)
    }
  }

  func testExecute_metadataWrapperCreationFails_throws() async throws {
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

    do {
      try await useCase.execute(for: mockDeferredCredential)
    } catch {
      XCTAssertEqual(error as? CredentialIssuerMetadataWrapperError, .selectedCredentialNotFound)
    }
  }

  func testExecute_fetchDeferredCredentialServiceThrowsInvalidCredential_throws() async throws {
    fetchDeferredCredentialService.callAsFunctionForThrowableError = OpenID4VCIRepositoryError.invalidCredential

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateDeferredCredentialCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.progressionState, .invalid)
  }

  func testExecute_fetchDeferredCredentialServiceThrowsAnyException_setStateToIssuanceFailed() async throws {
    fetchDeferredCredentialService.callAsFunctionForThrowableError = TestingError.error

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateDeferredCredentialCallsCount, 1)
    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.progressionState, .issuanceFailed)
  }

  func testExecute_credentialDidNotSameAsMetadata_issuanceFailed() async throws {
    actorIdentityValidator.validateIssuerDidMetadataJwsThrowableError = GovernanceError.unverifiedActor

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.progressionState, .issuanceFailed)
  }

  func testExecute_protectedIssuanceValidatorThrows_issuanceFailed() async throws {
    protectedIssuanceValidator.callAsFunctionIssuerDidVcSchemaIdMetadataWrapperThrowableError = TestingError.error

    try await useCase.execute(for: mockDeferredCredential)

    XCTAssertEqual(credentialRepository.updateDeferredCredentialReceivedDeferredCredential?.progressionState, .issuanceFailed)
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
  private var jwsSignatureValidatorMock: JWSSignatureValidatorMock<VcSdJwt>!
  private var protectedIssuanceValidator: ProtectedIssuanceValidatorProtocolSpy!
  private var actorIdentityValidator: ActorIdentityValidatorProtocolSpy!

  private let mockDeferredCredential = DeferredCredential.Mock.sample
  private let updatedDeferredCredential = DeferredCredential(
    transactionId: "transactionId",
    endpoint: "endpoint",
    format: .vcSdJwt,
    issuerUrl: issuerUrl,
    authentication: CredentialAuthentication(accessToken: "accessToken"))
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
    let jwsSignatureValidatorMock: JWSSignatureValidatorMock<VcSdJwt> = JWSSignatureValidatorMock()
    self.jwsSignatureValidatorMock = jwsSignatureValidatorMock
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
    Container.shared.jwsSignatureValidator.register { jwsSignatureValidatorMock }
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
    credentialRepository.createVerifiableCredentialReturnValue = repositoryCredential
    credentialRepository.updateDeferredCredentialReturnValue = updatedDeferredCredential
    checkAndUpdateCredentialStatusUseCase.callAsFunctionForReturnValue = updatedCredential
  }
}
