import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnyCredentialFormat
@testable import BITAppInfo
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITJWT
@testable import BITOpenID
@testable import BITTestingCore
@testable import BITVault

// swiftlint:disable implicitly_unwrapped_optional force_unwrapping force_try force_cast

@Suite(.container)
struct RefreshVerifiableCredentialUseCaseTests: @unchecked Sendable {

  // MARK: Lifecycle

  init() {
    registerMocks()
    createSuccessState()
    useCase = RefreshVerifiableCredentialUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_refreshesAndUpdatesCredential() async throws {
    let refreshedCredential = try await useCase(credential, userInitiated: true)

    #expect(fetchMetadataUseCase.callAsFunctionForCallsCount == 1)
    #expect(fetchMetadataUseCase.callAsFunctionForReceivedIssuerURL == credential.issuerUrl)

    #expect(refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationCallsCount == 1)
    #expect(
      refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationReceivedArguments?.metadataWrapper.credentialConfigurationId ==
        credential.selectedConfigurationId)
    #expect(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesCallsCount == 1)
    #expect(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesReceivedArguments?.batchSize == Self.metadataJwsMock.payload.credentialIssuerMetadata.batchCredentialIssuance?.batchSize)
    #expect(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesReceivedArguments?.proofTypes == Self.metadataJwsMock.payload.credentialIssuerMetadata.credentialConfigurationsSupported.first?.value.proofTypesSupported)
    #expect(refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationReceivedArguments?.holderBindings?.count == 1)
    #expect(refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationReceivedArguments?.holderBindings == holderBindings)
    #expect(keyBindingGenerator.generateFromCallsCount == 1)
    let expectedAuthorization = IssuanceAuthorization(
      accessToken: AccessToken(
        accessToken: credential.authentication.accessToken,
        tokenType: credential.authentication.tokenType,
        refreshToken: credential.authentication.refreshToken))
    #expect(refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationReceivedArguments?.authorization == expectedAuthorization)

    #expect(actorIdentityValidator.validateIssuerDidMetadataJwsCallsCount == 1)
    #expect(actorIdentityValidator.validateIssuerDidMetadataJwsReceivedArguments?.issuerDid == anyCredential.issuer)
    #expect(actorIdentityValidator.validateIssuerDidMetadataJwsReceivedArguments?.metadataJws == Self.metadataJwsMock)

    #expect(fetchVcMetadataUseCase.executeAnyCredentialCallsCount == 1)
    #expect(fetchVcMetadataUseCase.executeAnyCredentialReceivedAnyCredential?.raw == anyCredential.raw)

    #expect(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount == 1)
    #expect(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawOcaBundle == rawOcaBundle)
    #expect(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawVcSchema == rawVcSchemaMock)
    #expect(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.credentialsWithKeyBinding.first?.keyBinding ==
        Self.refreshedKeyBinding)
    let expectedAuthentication = CredentialAuthentication(
      accessToken: refreshedAccessToken.accessToken,
      tokenType: refreshedAccessToken.tokenType,
      refreshToken: refreshedAccessToken.refreshToken,
      dpopBinding: dpopKeyBinding)
    #expect(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.authentication == expectedAuthentication)

    #expect(credentialRepository.applyRefreshCallsCount == 1)
    #expect(credentialRepository.applyRefreshReceivedCredential?.id == credential.id)
    #expect(credentialRepository.applyRefreshReceivedCredential?.createdAt == credential.createdAt)
    #expect(credentialRepository.applyRefreshReceivedCredential?.refreshedAt == Self.dateMock)
    #expect(credentialRepository.applyRefreshReceivedCredential?.authentication.accessToken == refreshedAccessToken.accessToken)

    #expect(checkAndUpdateCredentialStatusUseCase.callAsFunctionForCallsCount == 1)
    #expect(checkAndUpdateCredentialStatusUseCase.callAsFunctionForReceivedCredential == savedCredential)
    #expect(refreshedCredential == checkedCredential)
  }

  @Test
  func callAsFunction_credentialId_refreshesTheStoredCredential() async throws {
    credentialRepository.getIdReturnValue = credential

    let refreshedCredential = try await useCase(credentialId: credential.id)

    #expect(credentialRepository.getIdReceivedId == credential.id)
    #expect(credentialRepository.applyRefreshReceivedCredential?.id == credential.id)
    #expect(refreshedCredential == checkedCredential)
  }

  @Test
  func callAsFunction_credentialIdOfADeferredCredential_throwsUnsupportedCredential() async {
    credentialRepository.getIdReturnValue = DeferredCredential.Mock.sample

    await #expect(throws: CredentialRepositoryError.unsupportedCredential) {
      _ = try await useCase(credentialId: DeferredCredential.Mock.sample.id)
    }
    #expect(!fetchMetadataUseCase.callAsFunctionForCalled)
  }

  @Test
  func callAsFunction_userInitiated_overwritesPreviousUserUpdateDate() async throws {
    let credential = Self.credentialWith(refreshedAt: Self.lastUserUpdateDate)

    _ = try await useCase(credential, userInitiated: true)

    #expect(credentialRepository.applyRefreshReceivedCredential?.refreshedAt == Self.dateMock)
  }

  @Test
  func callAsFunction_automatic_keepsLastUserUpdateDate() async throws {
    let credential = Self.credentialWith(refreshedAt: Self.lastUserUpdateDate)

    _ = try await useCase(credential, userInitiated: false)

    #expect(credentialRepository.applyRefreshReceivedCredential?.refreshedAt == Self.lastUserUpdateDate)
    #expect(credentialRepository.applyRefreshReceivedCredential?.lastRefreshAttemptAt == Self.dateMock)
  }

  @Test
  func callAsFunction_automatic_neverUpdatedCredential_leavesRefreshedAtEmpty() async throws {
    let credential = Self.credentialWith(refreshedAt: nil)

    _ = try await useCase(credential, userInitiated: false)

    #expect(credentialRepository.applyRefreshReceivedCredential?.refreshedAt == nil)
    #expect(credentialRepository.applyRefreshReceivedCredential?.lastRefreshAttemptAt == Self.dateMock)
  }

  @Test
  func callAsFunction_hardwareBoundDPoP_resolvesKeyPairAsSecureEnclave() async throws {
    let dpopBinding = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .hardware)
    keyManager.getKeyPairWithIdentifierAlgorithmQueryReturnValue = Self.vaultKeyPair(for: dpopBinding.id)

    _ = try await useCase(Self.createCredential(dpopBinding: dpopBinding))

    #expect(keyManager.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.identifier == dpopBinding.id.uuidString)
    let authorization = refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationReceivedArguments?.authorization
    #expect(authorization?.dpopKeyPair?.identifier == dpopBinding.id.uuidString)
    #expect(authorization?.dpopKeyPair?.options?.contains(.secureEnclave) == true)
  }

  @Test
  func callAsFunction_softwareBoundDPoP_resolvesKeyPairWithoutSecureEnclave() async throws {
    let dpopBinding = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .software)
    keyManager.getKeyPairWithIdentifierAlgorithmQueryReturnValue = Self.vaultKeyPair(for: dpopBinding.id)

    _ = try await useCase(Self.createCredential(dpopBinding: dpopBinding))

    #expect(keyManager.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.identifier == dpopBinding.id.uuidString)
    let authorization = refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationReceivedArguments?.authorization
    #expect(authorization?.dpopKeyPair?.identifier == dpopBinding.id.uuidString)
    #expect(authorization?.dpopKeyPair?.options?.contains(.secureEnclave) != true)
  }

  @Test(arguments: VerifiableCredential.ProgressState.allCases.filter { $0 != .accepted })
  func callAsFunction_notAcceptedCredential_returnsCredentialAsIs(status: VerifiableCredential.ProgressState) async throws {
    var credential = credential
    credential.progressionState = status

    let refreshedCredential = try await useCase(credential, userInitiated: true)

    #expect(refreshedCredential == credential)
    #expect(!holderBindingsGenerator.callAsFunctionBatchSizeProofTypesCalled)
    #expect(!credentialRepository.applyRefreshCalled && !credentialRepository.recordRefreshAttemptCredentialIdAtCalled)
  }

  @Test
  func callAsFunction_noRefreshToken_returnsCredentialAsIs() async throws {
    let credential = Self.createCredential(refreshToken: nil)

    let refreshedCredential = try await useCase(credential, userInitiated: true)

    #expect(refreshedCredential == credential)
    #expect(!holderBindingsGenerator.callAsFunctionBatchSizeProofTypesCalled)
    #expect(!credentialRepository.applyRefreshCalled && !credentialRepository.recordRefreshAttemptCredentialIdAtCalled)
  }

  @Test(arguments: CredentialStatus.allCases.filter { $0 != .revoked })
  func callAsFunction_notRevokedCredential_refreshesCredential(status: CredentialStatus) async throws {
    credentialStatusValidator.callAsFunctionReturnValue = [UUID(): status]

    let refreshedCredential = try await useCase(credential, userInitiated: true)

    #expect(refreshedCredential == checkedCredential)
    #expect(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesCalled)
    #expect(credentialRepository.applyRefreshCalled)
  }

  @Test
  func callAsFunction_revokedCredential_returnsCredentialAsIs() async throws {
    credentialStatusValidator.callAsFunctionReturnValue = [UUID(): .revoked]

    let refreshedCredential = try await useCase(credential, userInitiated: true)

    #expect(refreshedCredential == credential)
    #expect(!holderBindingsGenerator.callAsFunctionBatchSizeProofTypesCalled)
    #expect(!credentialRepository.applyRefreshCalled && !credentialRepository.recordRefreshAttemptCredentialIdAtCalled)
  }

  @Test
  func callAsFunction_partlyRevokedBatch_refreshesCredential() async throws {
    credentialStatusValidator.callAsFunctionReturnValue = [UUID(): .revoked, UUID(): .valid]

    let refreshedCredential = try await useCase(credential)

    #expect(refreshedCredential == checkedCredential)
    #expect(credentialRepository.applyRefreshCalled)
  }

  @Test
  func callAsFunction_refreshDisabled_returnsCredentialAsIs() async throws {
    fetchMetadataUseCase.callAsFunctionForReturnValue = CredentialIssuerMetadataJWT.Mock.sample(credentialRefreshDisabled: true)

    let refreshedCredential = try await useCase(credential, userInitiated: true)

    #expect(refreshedCredential == credential)
    #expect(!holderBindingsGenerator.callAsFunctionBatchSizeProofTypesCalled)
    #expect(!credentialRepository.applyRefreshCalled && !credentialRepository.recordRefreshAttemptCredentialIdAtCalled)
  }

  @Test
  func callAsFunction_currentCredentialHasNoProfile_refreshesCredential() async throws {
    swissProfileStatusEvaluator.callAsFunctionReturnValue = nil
    swissProfileStatusEvaluator.callAsFunctionAnyCredentialReturnValue = SwissProfile.Status(kind: .endOfLife)

    let refreshedCredential = try await useCase(credential, userInitiated: true)

    #expect(refreshedCredential == checkedCredential)
  }

  @Test
  func callAsFunction_refreshCredentialHasNewerProfile_refreshesCredential() async throws {
    swissProfileStatusEvaluator.callAsFunctionReturnValue = SwissProfile.Status(kind: .endOfLife)
    swissProfileStatusEvaluator.callAsFunctionAnyCredentialReturnValue = SwissProfile.Status(kind: .deprecated)

    let refreshedCredential = try await useCase(credential, userInitiated: true)

    #expect(refreshedCredential == checkedCredential)
  }

  @Test
  func callAsFunction_refreshCredentialHasOlderProfile_throws() async throws {
    swissProfileStatusEvaluator.callAsFunctionReturnValue = SwissProfile.Status(kind: .current)
    swissProfileStatusEvaluator.callAsFunctionAnyCredentialReturnValue = SwissProfile.Status(kind: .deprecated)

    await #expect(throws: RefreshVerifiableCredentialUseCaseError.invalidSwissProfileStatus) {
      _ = try await useCase(credential, userInitiated: true)
    }
    #expect(credentialRepository.recordRefreshAttemptCredentialIdAtReceivedArguments?.date == Self.dateMock)
    #expect(credentialKeyRepository.deleteCallsCount == holderBindings.count)
    #expect(credentialKeyRepository.deleteReceivedInvocations == holderBindings.map(\.keyPair))
  }

  @Test
  func callAsFunction_refreshCredentialHasNoProfile_throws() async throws {
    swissProfileStatusEvaluator.callAsFunctionReturnValue = SwissProfile.Status(kind: .current)
    swissProfileStatusEvaluator.callAsFunctionAnyCredentialReturnValue = nil

    await #expect(throws: RefreshVerifiableCredentialUseCaseError.invalidSwissProfileStatus) {
      _ = try await useCase(credential, userInitiated: true)
    }
    #expect(credentialRepository.recordRefreshAttemptCredentialIdAtReceivedArguments?.date == Self.dateMock)
    #expect(credentialKeyRepository.deleteCallsCount == holderBindings.count)
    #expect(credentialKeyRepository.deleteReceivedInvocations == holderBindings.map(\.keyPair))
  }

  @Test
  func callAsFunction_deferredResponse_throws() async throws {
    refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationReturnValue = FetchAnyCredentialResult(
      credentials: .deferred(DeferredCredentialContext.Mock.sample),
      authorization: IssuanceAuthorization(accessToken: refreshedAccessToken))

    do {
      _ = try await useCase(credential, userInitiated: true)
      Issue.record("Expected deferredCredentialResponseNotSupported")
    } catch RefreshVerifiableCredentialUseCaseError.deferredCredentialResponseNotSupported {
      #expect(credentialRepository.recordRefreshAttemptCredentialIdAtReceivedArguments?.date == Self.dateMock)
      #expect(credentialKeyRepository.deleteCallsCount == holderBindings.count)
      #expect(credentialKeyRepository.deleteReceivedInvocations == holderBindings.map(\.keyPair))
    } catch {
      Issue.record("Expected deferredCredentialResponseNotSupported, got \(error)")
    }
  }

  @Test
  func callAsFunction_refreshFails_deletesHolderBindings() async {
    let secondKeyPair = VaultKeyPair.Mock.ES256SavePermanently(id: UUID())
    let generatedHolderBindings = holderBindings + [HolderBinding(keyPair: secondKeyPair)]
    holderBindingsGenerator.callAsFunctionBatchSizeProofTypesReturnValue = generatedHolderBindings
    refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationThrowableError = TestingError.error

    await XCTAssertThrowsErrorAsync(try await useCase(credential, userInitiated: true)) { error in
      #expect(error as? TestingError == .error)
    }

    #expect(credentialKeyRepository.deleteCallsCount == generatedHolderBindings.count)
    #expect(credentialKeyRepository.deleteReceivedInvocations == generatedHolderBindings.map(\.keyPair))
    #expect(credentialRepository.recordRefreshAttemptCredentialIdAtReceivedArguments?.date == Self.dateMock)
  }

  @Test
  func callAsFunction_applyRefreshFails_deletesHolderBindings() async {
    credentialRepository.applyRefreshThrowableError = TestingError.error

    await XCTAssertThrowsErrorAsync(try await useCase(credential)) { error in
      #expect(error as? TestingError == .error)
    }

    #expect(credentialKeyRepository.deleteReceivedInvocations == holderBindings.map(\.keyPair))
    #expect(!checkAndUpdateCredentialStatusUseCase.callAsFunctionForCalled)
  }

  @Test
  func callAsFunction_credentialCountMismatch_deletesHolderBindings() async {
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyPairsThrowableError = MapCredentialsToKeyBindingsUseCaseError.credentialCountMismatch

    await XCTAssertThrowsErrorAsync(try await useCase(credential, userInitiated: true)) { error in
      #expect(error as? MapCredentialsToKeyBindingsUseCaseError == .credentialCountMismatch)
    }

    #expect(credentialKeyRepository.deleteCallsCount == holderBindings.count)
    #expect(credentialKeyRepository.deleteReceivedInvocations == holderBindings.map(\.keyPair))
    #expect(credentialRepository.recordRefreshAttemptCredentialIdAtReceivedArguments?.date == Self.dateMock)
  }

  @Test
  func callAsFunction_credentialDidNotSameAsMetadata_throwsUnverifiedActor() async throws {
    actorIdentityValidator.validateIssuerDidMetadataJwsThrowableError = GovernanceError.unverifiedActor

    await XCTAssertThrowsErrorAsync(try await useCase(credential, userInitiated: true)) { error in
      #expect(error as? GovernanceError == .unverifiedActor)
      #expect(credentialRepository.recordRefreshAttemptCredentialIdAtReceivedArguments?.date == Self.dateMock)
    }
  }

  @Test
  func callAsFunction_invalidActorIdentity_terminatesInteraction() async throws {
    fetchMetadataUseCase.callAsFunctionForThrowableError = GovernanceError.unverifiedActor

    await XCTAssertThrowsErrorAsync(try await useCase(credential, userInitiated: true)) { error in
      #expect(error as? GovernanceError == .unverifiedActor)
      #expect(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesCallsCount == 0)
      #expect(refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationCallsCount == 0)
      #expect(credentialRepository.recordRefreshAttemptCredentialIdAtReceivedArguments?.date == Self.dateMock)
    }
  }

  @Test
  func callAsFunction_protectedIssuanceValidatorThrows_throws() async throws {
    protectedIssuanceValidator.callAsFunctionIssuerDidVcSchemaIdMetadataWrapperThrowableError = TestingError.error

    await XCTAssertThrowsErrorAsync(try await useCase(credential, userInitiated: true)) { error in
      #expect(error as? TestingError == .error)
      #expect(credentialRepository.recordRefreshAttemptCredentialIdAtReceivedArguments?.date == Self.dateMock)
    }
  }

  @Test
  func callAsFunction_success_keepsThePreviousKeyBindings() async throws {
    let refreshedCredential = credentialWith(bundleItems: [
      BundleItem(payload: CredentialPayload.Mock.default, keyBinding: Self.refreshedKeyBinding),
    ])
    credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReturnValue = refreshedCredential
    credentialRepository.applyRefreshReturnValue = refreshedCredential
    checkAndUpdateCredentialStatusUseCase.callAsFunctionForReturnValue = refreshedCredential

    _ = try await useCase(credential, userInitiated: true)

    #expect(credentialRepository.applyRefreshCallsCount == 1)
    #expect(keyManager.deleteKeyPairWithIdentifierAlgorithmCallsCount == 0)
    #expect(credentialKeyRepository.deleteCallsCount == 0)
  }

  @Test
  func callAsFunction_batchResponse_validatesIssuerDid() async throws {
    refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationReturnValue = FetchAnyCredentialResult(
      credentials: .credential([anyCredential]),
      authorization: IssuanceAuthorization(accessToken: refreshedAccessToken))
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyPairsReturnValue = [
      CredentialWithKeyBinding(credential: anyCredential, keyBinding: Self.refreshedKeyBinding),
    ]

    _ = try await useCase(credential, userInitiated: true)

    #expect(actorIdentityValidator.validateIssuerDidMetadataJwsCallsCount == 1)
    #expect(actorIdentityValidator.validateIssuerDidMetadataJwsReceivedArguments?.issuerDid == anyCredential.issuer)
  }

  // MARK: Private

  private static let dateMock = Date(timeIntervalSince1970: 1_700_000_000)
  private static let lastUserUpdateDate = Date(timeIntervalSince1970: 1_600_000_000)
  private static let refreshedKeyPair = VaultKeyPair.Mock.ES256SavePermanently(id: UUID())
  private static let refreshedKeyBinding = KeyBinding(
    id: UUID(),
    algorithm: refreshedKeyPair.algorithm.rawValue,
    bindingType: .software)

  private static let metadataJwsMock = CredentialIssuerMetadataJWT.Mock.sample
  private static let keyBinding = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .software)

  private let anyCredential: AnyCredential = MockAnyCredential()
  private let generatedCredential: VerifiableCredential = .Mock.sampleDisplaysEmpty
  private let savedCredential: VerifiableCredential = .Mock.sample
  private let checkedCredential: VerifiableCredential = .Mock.sampleWithoutKeyBinding
  private let refreshedAccessToken = AccessToken(
    accessToken: "refreshed-access-token",
    tokenType: .bearer,
    refreshToken: "refreshed-refresh-token")
  private let dpopKeyBinding = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .software)
  private let secondRefreshedKeyBinding = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .software)
  private let holderBindings = [HolderBinding(keyPair: refreshedKeyPair)]
  private let rawVcSchemaMock = Data("rawVcSchema".utf8)
  private let rawOcaBundle = Data("rawOcaBundle".utf8)

  private var useCase: RefreshVerifiableCredentialUseCase!

  private var credentialStatusValidator: CredentialStatusValidatorProtocolSpy!
  private var fetchMetadataUseCase: FetchMetadataUseCaseProtocolSpy!
  private var refreshAnyCredentialUseCase: RefreshAnyVerifiableCredentialUseCaseProtocolSpy!
  private var holderBindingsGenerator: HolderBindingsGeneratorProtocolSpy!
  private var keyManager: KeyManagerProtocolSpy!
  private var fetchVcMetadataUseCase: FetchVcMetadataUseCaseProtocolSpy!
  private var credentialGenerator: CredentialGeneratorProtocolSpy!
  private var credentialKeyRepository: CredentialKeyRepositoryProtocolSpy!
  private var credentialRepository: CredentialRepositoryProtocolSpy!
  private var checkAndUpdateCredentialStatusUseCase: CheckAndUpdateCredentialStatusUseCaseProtocolSpy!
  private var mapCredentialsToKeyBindingsUseCase: MapCredentialsToKeyBindingsUseCaseProtocolSpy!
  private var keyBindingGenerator: KeyBindingGeneratorProtocolSpy!
  private var protectedIssuanceValidator: ProtectedIssuanceValidatorProtocolSpy!
  private var actorIdentityValidator: ActorIdentityValidatorProtocolSpy!
  private var swissProfileStatusEvaluator: SwissProfileStatusEvaluatorProtocolSpy!

  private var credential = createCredential()

  private static func createCredential(
    refreshToken: String? = "stored-refresh-token",
    dpopBinding: KeyBinding? = nil)
    -> VerifiableCredential
  {
    var credential = VerifiableCredential.Mock.sampleWithoutKeyBinding
    credential.bundleItems = [BundleItem(payload: CredentialPayload.Mock.default, keyBinding: keyBinding)]
    credential.authentication = CredentialAuthentication(
      accessToken: "stored-access-token",
      refreshToken: refreshToken,
      dpopBinding: dpopBinding)
    credential.issuerUrl = metadataJwsMock.payload.credentialIssuerMetadata.credentialIssuer
    credential.selectedConfigurationId = CredentialIssuerMetadataWrapper.Mock.sample.credentialConfigurationId
    return credential
  }

  private static func credentialWith(refreshedAt: Date?) -> VerifiableCredential {
    var credential = createCredential()
    credential.refreshedAt = refreshedAt
    return credential
  }

  private static func vaultKeyPair(for id: UUID) -> VaultKeyPair {
    VaultKeyPair(
      identifier: id.uuidString,
      privateKey: VaultKeyPair.Mock.ES256.privateKey,
      algorithm: .eciesEncryptionStandardVariableIVX963SHA256AESGCM)
  }

  private mutating func registerMocks() {
    let credentialStatusValidator = CredentialStatusValidatorProtocolSpy()
    let fetchMetadataUseCase = FetchMetadataUseCaseProtocolSpy()
    let refreshAnyCredentialUseCase = RefreshAnyVerifiableCredentialUseCaseProtocolSpy()
    let holderBindingsGenerator = HolderBindingsGeneratorProtocolSpy()
    let keyManager = KeyManagerProtocolSpy()
    let fetchVcMetadataUseCase = FetchVcMetadataUseCaseProtocolSpy()
    let credentialGenerator = CredentialGeneratorProtocolSpy()
    let credentialKeyRepository = CredentialKeyRepositoryProtocolSpy()
    let credentialRepository = CredentialRepositoryProtocolSpy()
    let checkAndUpdateCredentialStatusUseCase = CheckAndUpdateCredentialStatusUseCaseProtocolSpy()
    let mapCredentialsToKeyBindingsUseCase = MapCredentialsToKeyBindingsUseCaseProtocolSpy()
    let keyBindingGenerator = KeyBindingGeneratorProtocolSpy()
    let protectedIssuanceValidator = ProtectedIssuanceValidatorProtocolSpy()
    let actorIdentityValidator = ActorIdentityValidatorProtocolSpy()
    let swissProfileStatusEvaluator = SwissProfileStatusEvaluatorProtocolSpy()

    self.credentialStatusValidator = credentialStatusValidator
    self.fetchMetadataUseCase = fetchMetadataUseCase
    self.refreshAnyCredentialUseCase = refreshAnyCredentialUseCase
    self.holderBindingsGenerator = holderBindingsGenerator
    self.keyManager = keyManager
    self.fetchVcMetadataUseCase = fetchVcMetadataUseCase
    self.credentialGenerator = credentialGenerator
    self.credentialKeyRepository = credentialKeyRepository
    self.credentialRepository = credentialRepository
    self.checkAndUpdateCredentialStatusUseCase = checkAndUpdateCredentialStatusUseCase
    self.mapCredentialsToKeyBindingsUseCase = mapCredentialsToKeyBindingsUseCase
    self.keyBindingGenerator = keyBindingGenerator
    self.protectedIssuanceValidator = protectedIssuanceValidator
    self.actorIdentityValidator = actorIdentityValidator
    self.swissProfileStatusEvaluator = swissProfileStatusEvaluator

    Container.shared.credentialStatusValidator.register { credentialStatusValidator }
    Container.shared.fetchMetadataUseCase.register { fetchMetadataUseCase }
    Container.shared.refreshAnyVerifiableCredentialUseCase.register { refreshAnyCredentialUseCase }
    Container.shared.holderBindingsGenerator.register { holderBindingsGenerator }
    Container.shared.keyManager.register { keyManager }
    Container.shared.fetchVcMetadataUseCase.register { fetchVcMetadataUseCase }
    Container.shared.credentialGenerator.register { credentialGenerator }
    Container.shared.credentialKeyRepository.register { credentialKeyRepository }
    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.checkAndUpdateCredentialStatusUseCase.register { checkAndUpdateCredentialStatusUseCase }
    Container.shared.mapCredentialsToKeyBindingsUseCase.register { mapCredentialsToKeyBindingsUseCase }
    Container.shared.keyBindingGenerator.register { keyBindingGenerator }
    Container.shared.protectedIssuanceValidator.register { protectedIssuanceValidator }
    Container.shared.actorIdentityValidator.register { actorIdentityValidator }
    Container.shared.swissProfileStatusEvaluator.register { swissProfileStatusEvaluator }
    Container.shared.trustEnvironmentDidRegex.register { #/^did:tdw:mock=:mock\.swiyu\.admin\.ch:.*/# }
    Container.shared.currentDate.register { Self.dateMock }
  }

  private func createSuccessState() {
    credentialStatusValidator.callAsFunctionReturnValue = [UUID(): .valid]
    fetchMetadataUseCase.callAsFunctionForReturnValue = Self.metadataJwsMock
    refreshAnyCredentialUseCase.callAsFunctionMetadataWrapperHolderBindingsAuthorizationReturnValue = FetchAnyCredentialResult(
      credentials: .credential([anyCredential]),
      authorization: IssuanceAuthorization(accessToken: refreshedAccessToken, dpopKeyPair: VaultKeyPair.Mock.ES256))
    holderBindingsGenerator.callAsFunctionBatchSizeProofTypesReturnValue = holderBindings
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyPairsReturnValue = [CredentialWithKeyBinding(credential: anyCredential, keyBinding: Self.refreshedKeyBinding)]
    keyBindingGenerator.generateFromReturnValue = dpopKeyBinding
    fetchVcMetadataUseCase.executeAnyCredentialReturnValue = (rawVcSchemaMock, rawOcaBundle)
    credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReturnValue = generatedCredential
    credentialRepository.applyRefreshReturnValue = savedCredential
    checkAndUpdateCredentialStatusUseCase.callAsFunctionForReturnValue = checkedCredential
    swissProfileStatusEvaluator.callAsFunctionAnyCredentialReturnValue = SwissProfile.Status(kind: .current)
  }

  private func credentialWith(bundleItems: [BundleItem]) -> VerifiableCredential {
    var credential = generatedCredential
    credential.bundleItems = bundleItems
    if let nextPresentableBundleItemId = bundleItems.first?.id {
      credential.nextPresentableBundleItemId = nextPresentableBundleItemId
    }
    return credential
  }
}
