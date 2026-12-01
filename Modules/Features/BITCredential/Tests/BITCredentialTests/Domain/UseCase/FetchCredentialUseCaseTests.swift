import FactoryKit
import Spyable
import XCTest
@testable import BITActivity
@testable import BITAnyCredentialFormat
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITJWT
@testable import BITOpenID
@testable import BITTestingCore
@testable import BITVault

// MARK: - FetchCredentialUseCaseTests

// swiftlint:disable implicitly_unwrapped_optional force_unwrapping force_cast

final class FetchCredentialUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    Container.shared.reset()
    registerMocks()

    useCase = FetchCredentialUseCase()

    success()
  }

  func testCallAsFunction_validResultCredentialAndTrustStatement_returnsBoth() async throws {
    let credential = try await useCase(from: offer)

    XCTAssertEqual(credential as? VerifiableCredential, updatedCredential)
  }

  func testCallAsFunction_validResultDeferredCredential_returns() async throws {
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReturnValue = FetchAnyCredentialResult(
      credentials: .deferred(mockDeferredCredentialRequest),
      accessToken: mockAccessToken,
      tokenType: .bearer)

    let credential = try await useCase(from: offer)

    if let deferredCredential = credential as? DeferredCredential {
      XCTAssertEqual(deferredCredential.authentication.accessToken, mockDeferredCredentialRequest.accessToken.accessToken)
      XCTAssertEqual(deferredCredential.endpoint, mockDeferredCredentialRequest.endpoint)
      XCTAssertEqual(deferredCredential.transactionId, mockDeferredCredentialRequest.transactionId)
      XCTAssertEqual(deferredCredential.format, mockDeferredCredentialRequest.format)

      XCTAssertEqual(fetchVcMetadataUseCase.executeMetadataCallsCount, 1)
      XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 1)
      XCTAssertEqual(fetchMetadataUseCase.callAsFunctionForCallsCount, 1)
      XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsCallsCount, 0)
      XCTAssertEqual(credentialRepository.createVerifiableCredentialCallsCount, 0)
      XCTAssertEqual(checkAndUpdateCredentialStatusUseCase.callAsFunctionCallsCount, 0)
    }
  }

  func testCallAsFunction_validResultDeferredCredential_argumentsPassed() async throws {
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReturnValue = FetchAnyCredentialResult(
      credentials: .deferred(mockDeferredCredentialRequest),
      accessToken: mockAccessToken,
      tokenType: .bearer)

    _ = try await useCase(from: offer)

    XCTAssertEqual(fetchMetadataUseCase.callAsFunctionForReceivedIssuerURL, offer.issuer)
    XCTAssertEqual(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesReceivedArguments?.batchSize, Self.metadataJws.payload.credentialIssuerMetadata.batchCredentialIssuance?.batchSize)
    XCTAssertEqual(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesReceivedArguments?.proofTypes, Self.metadataJws.payload.credentialIssuerMetadata.credentialConfigurationsSupported.first?.value.proofTypesSupported)
    XCTAssertEqual(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReceivedArguments?.offer, offer)
    XCTAssertEqual(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReceivedArguments?.metadataWrapper.metadataJws, Self.metadataJws)
    XCTAssertEqual(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReceivedArguments?.holderBindings, mockHolderBindings)
    XCTAssertNil(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReceivedArguments?.transactionCode)

    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.deferredCredentialContext, mockDeferredCredentialRequest)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.keyBindings, [mockCredentialKeyBinding])
    XCTAssertEqual(
      credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.metadataWrapper.metadataJws, Self.metadataJws)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawOcaBundle, rawOcaBundleMock)
    XCTAssertEqual(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawVcSchema, rawVcSchemaMock)
    XCTAssertEqual(
      credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.authentication.accessToken,
      mockDeferredCredentialRequest.accessToken.accessToken)
    XCTAssertEqual(
      credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.authentication.refreshToken,
      mockDeferredCredentialRequest.accessToken.refreshToken)
  }

  func testCallAsFunction_validResultDeferredCredential_passesAllKeyBindingsToGenerator() async throws {
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReturnValue = FetchAnyCredentialResult(
      credentials: .deferred(mockDeferredCredentialRequest),
      accessToken: mockAccessToken,
      tokenType: .bearer)
    holderBindingsGenerator.callAsFunctionBatchSizeProofTypesReturnValue = HolderBinding.Mock.batch

    _ = try await useCase(from: offer)

    XCTAssertEqual(
      Set(credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.keyBindings.map(\.id.uuidString) ?? []),
      Set(HolderBinding.Mock.batch.map(\.keyPair.identifier)))
  }

  func testCallAsFunction_validResultCredential_callsCount() async throws {
    _ = try await useCase(from: offer)

    XCTAssertEqual(fetchMetadataUseCase.callAsFunctionForCallsCount, 1)
    XCTAssertEqual(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesCallsCount, 1)
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsCallsCount, 1)
    XCTAssertEqual(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesCallsCount, 1)
    XCTAssertEqual(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeCallsCount, 1)
    XCTAssertEqual(keyBindingGenerator.generateFromCallsCount, 1)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialCallsCount, 1)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationCallsCount, 1)
    XCTAssertEqual(credentialRepository.createVerifiableCredentialCallsCount, 1)
    XCTAssertEqual(checkAndUpdateCredentialStatusUseCase.callAsFunctionForCallsCount, 1)
  }

  func testCallAsFunction_validResultCredential_argumentsPassed() async throws {
    _ = try await useCase(from: offer)

    XCTAssertEqual(fetchMetadataUseCase.callAsFunctionForReceivedIssuerURL, offer.issuer)
    XCTAssertEqual(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesReceivedArguments?.batchSize, Self.metadataJws.payload.credentialIssuerMetadata.batchCredentialIssuance?.batchSize)
    XCTAssertEqual(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesReceivedArguments?.proofTypes, Self.metadataJws.payload.credentialIssuerMetadata.credentialConfigurationsSupported.first?.value.proofTypesSupported)
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsReceivedArguments?.issuerDid, anyCredential.issuer)
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsReceivedArguments?.metadataJws, Self.metadataJws)
    XCTAssertEqual(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReceivedArguments?.offer, offer)
    XCTAssertEqual(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReceivedArguments?.metadataWrapper.metadataJws, Self.metadataJws)
    XCTAssertEqual(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReceivedArguments?.holderBindings, mockHolderBindings)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialReceivedAnyCredential?.raw, anyCredential.raw)

    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.credentialsWithKeyBinding.first?.credential.raw, anyCredential.raw)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.credentialsWithKeyBinding.first?.keyBinding, mockCredentialKeyBinding)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawOcaBundle, rawOcaBundleMock)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawVcSchema, rawVcSchemaMock)
    XCTAssertEqual(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.metadataWrapper.metadataJws, Self.metadataJws)

    XCTAssertEqual(checkAndUpdateCredentialStatusUseCase.callAsFunctionForReceivedCredential, repositoryCredential)
  }

  func testCallAsFunction_validResultCredential_passesRefreshTokenToCredentialGenerator() async throws {
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReturnValue = FetchAnyCredentialResult(
      credentials: .credential([anyCredential]),
      accessToken: mockAccessToken,
      tokenType: .bearer,
      refreshToken: "refresh-token")

    _ = try await useCase(from: offer)

    XCTAssertEqual(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.authentication.refreshToken,
      "refresh-token")
    XCTAssertEqual(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.authentication.accessToken,
      mockAccessToken)
  }

  func testCallAsFunction_immediateCredentialWithDPoP_persistsBindingAndKeepsKey() async throws {
    let dpopKeyPair = VaultKeyPair.Mock.ES256
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReturnValue = FetchAnyCredentialResult(
      credentials: .credential([anyCredential]),
      accessToken: mockAccessToken,
      tokenType: .dpop,
      refreshToken: nil,
      dpopKeyPair: dpopKeyPair)

    _ = try await useCase(from: offer)

    XCTAssertEqual(issuanceDPoPKeyRepository.deleteCallsCount, 0)
    XCTAssertEqual(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.authentication.dpopBinding?.id.uuidString,
      dpopKeyPair.identifier)
    XCTAssertEqual(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.authentication.dpopBinding?.algorithm,
      dpopKeyPair.algorithm.rawValue)
  }

  func testCallAsFunction_fetchOCAReturnsNil_passesNilAndReturnsBoth() async throws {
    fetchVcMetadataUseCase.executeAnyCredentialReturnValue = (nil, nil)

    let credential = try await useCase(from: offer)

    XCTAssertEqual(credential as? VerifiableCredential, updatedCredential)

    XCTAssertNil(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawOcaBundle)
    XCTAssertNil(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.rawVcSchema)
    XCTAssertEqual(checkAndUpdateCredentialStatusUseCase.callAsFunctionForReceivedCredential, repositoryCredential)
  }

  func testCallAsFunction_fetchMetadataFails_throwsError() async throws {
    fetchMetadataUseCase.callAsFunctionForThrowableError = TestingError.error

    do {
      _ = try await useCase(from: offer)
      XCTFail("Expected a TestingError.error instead")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testCallAsFunction_holderBindingsGeneratorFails_throwsError() async throws {
    holderBindingsGenerator.callAsFunctionBatchSizeProofTypesThrowableError = TestingError.error

    await XCTAssertThrowsErrorAsync(try await useCase(from: offer)) { error in
      XCTAssertEqual(error as? TestingError, .error)
      XCTAssertFalse(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeCalled)
    }
  }

  func testCallAsFunction_fetchAnyVerifiableCredential_throwsErrorAndDeletesKey() async throws {
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeThrowableError = TestingError.error

    do {
      _ = try await useCase(from: offer)
      XCTFail("Expected a TestingError.error instead")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
      XCTAssertEqual(credentialKeyRepository.deleteCallsCount, 1)
    }
  }

  func testCallAsFunction_batchResultWithoutBatchMetadata_throwsInvalidCredentialAndDeletesKey() async throws {
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReturnValue = FetchAnyCredentialResult(
      credentials: .credential([anyCredential, anyCredential]),
      accessToken: mockAccessToken,
      tokenType: .bearer)

    do {
      _ = try await useCase(from: offer)
      XCTFail("Expected a FetchCredentialUseCaseError.invalidBatchSize instead")
    } catch {
      XCTAssertEqual(error as? FetchCredentialUseCaseError, .invalidBatchSize)
      XCTAssertEqual(credentialKeyRepository.deleteCallsCount, 1)
    }
  }

  func testCallAsFunction_validBatchResult_returnsBothAndMapsCredentialsToKeyBindings() async throws {
    let metadataWithBatchSize = CredentialIssuerMetadataJWT.Mock.sample

    fetchMetadataUseCase.callAsFunctionForReturnValue = metadataWithBatchSize
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReturnValue = FetchAnyCredentialResult(
      credentials: .credential([anyCredential]),
      accessToken: mockAccessToken,
      tokenType: .bearer)

    let credential = try await useCase(from: offer)

    XCTAssertEqual(credential as? VerifiableCredential, updatedCredential)
    XCTAssertEqual(mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyPairsCallsCount, 1)
    XCTAssertEqual(mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyPairsReceivedArguments?.credentials.first?.raw, anyCredential.raw)
    XCTAssertEqual(mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyPairsReceivedArguments?.keyPairs.first?.identifier, mockHolderBindings.first?.keyPair.identifier)
    XCTAssertEqual(fetchVcMetadataUseCase.executeAnyCredentialReceivedAnyCredential?.raw, anyCredential.raw)
    XCTAssertEqual(credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.credentialsWithKeyBinding.first?.keyBinding, mockCredentialKeyBinding)
    XCTAssertEqual(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.authentication,
      CredentialAuthentication(accessToken: mockAccessToken))
  }

  func testCallAsFunction_validBatchResult_validatesIssuerDid() async throws {
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReturnValue = FetchAnyCredentialResult(
      credentials: .credential([anyCredential]),
      accessToken: mockAccessToken,
      tokenType: .bearer)
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyPairsReturnValue = [
      CredentialWithKeyBinding(credential: anyCredential, keyBinding: mockCredentialKeyBinding),
    ]

    _ = try await useCase(from: offer)

    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsCallsCount, 1)
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsReceivedArguments?.issuerDid, anyCredential.issuer)
  }

  func testCallAsFunction_validBatchResult_passesRefreshTokenToCredentialGenerator() async throws {
    let metadataWithBatchSize = CredentialIssuerMetadataJWT.Mock.sample
    let mappedCredential = CredentialWithKeyBinding(credential: anyCredential, keyBinding: mockCredentialKeyBinding)

    fetchMetadataUseCase.callAsFunctionForReturnValue = metadataWithBatchSize
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReturnValue = FetchAnyCredentialResult(
      credentials: .credential([anyCredential]),
      accessToken: mockAccessToken,
      tokenType: .bearer,
      refreshToken: "refresh-token")
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyPairsReturnValue = [mappedCredential]

    _ = try await useCase(from: offer)

    XCTAssertEqual(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.authentication.refreshToken,
      "refresh-token")
    XCTAssertEqual(
      credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReceivedArguments?.authentication.accessToken,
      mockAccessToken)
  }

  func testCallAsFunction_batchResultWithNoMappedCredential_throwsInvalidCredentialAndDeletesKey() async throws {
    fetchMetadataUseCase.callAsFunctionForReturnValue = CredentialIssuerMetadataJWT.Mock.sample
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReturnValue = FetchAnyCredentialResult(
      credentials: .credential([anyCredential]),
      accessToken: mockAccessToken,
      tokenType: .bearer)
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyPairsReturnValue = []

    do {
      _ = try await useCase(from: offer)
      XCTFail("Expected a FetchCredentialUseCaseError.invalidCredentialBinding instead")
    } catch {
      XCTAssertEqual(error as? FetchCredentialUseCaseError, .invalidCredentialBinding)
      XCTAssertEqual(credentialKeyRepository.deleteCallsCount, 1)
    }
  }

  func testCallAsFunction_credentialDidNotSameAsMetadata_throwsUnverifiedActor() async throws {
    actorIdentityValidator.validateIssuerDidMetadataJwsThrowableError = GovernanceError.unverifiedActor

    await XCTAssertThrowsErrorAsync(try await useCase(from: offer)) { error in
      XCTAssertEqual(error as? GovernanceError, .unverifiedActor)
    }
  }

  func testCallAsFunction_invalidActorIdentity_throwsBeforeFetchingCredential() async throws {
    fetchMetadataUseCase.callAsFunctionForThrowableError = GovernanceError.unverifiedActor

    await XCTAssertThrowsErrorAsync(try await useCase(from: offer)) { error in
      XCTAssertEqual(error as? GovernanceError, .unverifiedActor)
      XCTAssertEqual(holderBindingsGenerator.callAsFunctionBatchSizeProofTypesCallsCount, 0)
      XCTAssertEqual(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeCallsCount, 0)
    }
  }

  func testCallAsFunction_fetchVcMetadataFailure_throwsError() async throws {
    useCase = FetchCredentialUseCase()
    fetchVcMetadataUseCase.executeAnyCredentialThrowableError = TestingError.error

    do {
      _ = try await useCase(from: offer)
      XCTFail("Expected a TestingError.error instead")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testCallAsFunction_credentialGeneratorFailure_throwsError() async throws {
    credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationThrowableError = TestingError.error

    do {
      _ = try await useCase(from: offer)
      XCTFail("Expected a TestingError.error instead")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testCallAsFunction_credentialRepositoryFailure_throwsError() async throws {
    credentialRepository.createVerifiableCredentialThrowableError = TestingError.error

    do {
      _ = try await useCase(from: offer)
      XCTFail("Expected a TestingError.error instead")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testCallAsFunction_checkAndUpdateCredentialStatusFailure_returnsValidCredentialAndTrustStatement() async throws {
    checkAndUpdateCredentialStatusUseCase.callAsFunctionForThrowableError = TestingError.error

    let credential = try await useCase(from: offer)

    XCTAssertEqual(credential as? VerifiableCredential, repositoryCredential)
  }

  func testCallAsFunctionContext_usesContextMetadata() async throws {
    let credential = try await useCase(context: CredentialIssuanceContext.Mock.sample, transactionCode: nil)

    XCTAssertEqual(credential as? VerifiableCredential, updatedCredential)
    XCTAssertEqual(fetchMetadataUseCase.callAsFunctionForCallsCount, 0)
    XCTAssertEqual(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeCallsCount, 1)
    XCTAssertEqual(actorIdentityValidator.validateIssuerDidMetadataJwsCallsCount, 1)
  }

  func testCallAsFunctionContext_withTransactionCode_forwardsTransactionCode() async throws {
    _ = try await useCase(context: CredentialIssuanceContext.Mock.sample, transactionCode: "493536")

    XCTAssertEqual(fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReceivedArguments?.transactionCode, "493536")
  }

  func testCallAsFunctionContext_invalidTransactionCode_deletesHolderBindingsAndRethrows() async throws {
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeThrowableError = OpenID4VCIRepositoryError.invalidTransactionCode("invalid_tx_code")

    do {
      _ = try await useCase(context: CredentialIssuanceContext.Mock.sample, transactionCode: "000000")
      XCTFail("Expected an OpenID4VCIRepositoryError.invalidTransactionCode instead")
    } catch {
      XCTAssertEqual(error as? OpenID4VCIRepositoryError, .invalidTransactionCode("invalid_tx_code"))
    }
    XCTAssertEqual(credentialKeyRepository.deleteCallsCount, mockHolderBindings.count)
    XCTAssertFalse(credentialRepository.createVerifiableCredentialCalled)
  }

  func testCallAsFunctionContext_cancelledAfterIssuance_savesCredentialAndKeepsKeys() async throws {
    fetchVcMetadataUseCase.executeAnyCredentialClosure = { _ in
      withUnsafeCurrentTask { $0?.cancel() }
      return (self.rawVcSchemaMock, self.rawOcaBundleMock)
    }
    let fetchCredentialUseCase: FetchCredentialUseCase = useCase
    let context = CredentialIssuanceContext.Mock.sample

    let credential = try await Task { try await fetchCredentialUseCase(context: context, transactionCode: nil) }.value

    XCTAssertEqual(credential as? VerifiableCredential, updatedCredential)
    XCTAssertTrue(credentialRepository.createVerifiableCredentialCalled)
    XCTAssertFalse(credentialKeyRepository.deleteCalled)
  }

  // MARK: Private

  private static let metadataJws: JWS<CredentialIssuerMetadataJWT> = CredentialIssuerMetadataJWT.Mock.sampleNoBatch

  private var fetchMetadataUseCase: FetchMetadataUseCaseProtocolSpy!
  private var holderBindingsGenerator: HolderBindingsGeneratorProtocolSpy!
  private var fetchAnyVerifiableCredentialUseCase: FetchAnyVerifiableCredentialUseCaseProtocolSpy!
  private var fetchVcMetadataUseCase: FetchVcMetadataUseCaseProtocolSpy!
  private var credentialGenerator: CredentialGeneratorProtocolSpy!
  private var credentialRepository: CredentialRepositoryProtocolSpy!
  private var checkAndUpdateCredentialStatusUseCase: CheckAndUpdateCredentialStatusUseCaseProtocolSpy!
  private var credentialKeyRepository: CredentialKeyRepositoryProtocolSpy!
  private var issuanceDPoPKeyRepository: IssuanceDPoPKeyRepositoryProtocolSpy!
  private var mapCredentialsToKeyBindingsUseCase: MapCredentialsToKeyBindingsUseCaseProtocolSpy!
  private var keyBindingGenerator: KeyBindingGeneratorProtocolSpy!
  private var trustStatementValidator: TrustStatementValidatorProtocolSpy<IdentityTrustStatementJWT>!
  private var actorIdentityValidator: ActorIdentityValidatorProtocolSpy!
  private var useCase: FetchCredentialUseCase!

  private let generatedCredential: VerifiableCredential = .Mock.sample
  private let repositoryCredential: VerifiableCredential = .Mock.sampleWithoutKeyBinding
  private let updatedCredential: VerifiableCredential = .Mock.sampleDisplaysEmpty
  private let anyCredential: AnyCredential = MockAnyCredential()
  private let offer: CredentialOffer = .Mock.sample
  private let rawVcSchemaMock = Data("rawVcSchema".utf8)
  private let rawOcaBundleMock = Data("rawOcaBundle".utf8)
  private let mockAccessToken = "access-token"
  private let mockHolderBindings = HolderBinding.Mock.softwareKey
  private let mockDeferredCredentialRequest = DeferredCredentialContext.Mock.sample
  private var mockCredentialKeyBinding: KeyBinding!

  private func registerMocks() {
    let fetchMetadataUseCase = FetchMetadataUseCaseProtocolSpy()
    self.fetchMetadataUseCase = fetchMetadataUseCase
    let holderBindingsGenerator = HolderBindingsGeneratorProtocolSpy()
    self.holderBindingsGenerator = holderBindingsGenerator
    let fetchAnyVerifiableCredentialUseCase = FetchAnyVerifiableCredentialUseCaseProtocolSpy()
    self.fetchAnyVerifiableCredentialUseCase = fetchAnyVerifiableCredentialUseCase
    let fetchVcMetadataUseCase = FetchVcMetadataUseCaseProtocolSpy()
    self.fetchVcMetadataUseCase = fetchVcMetadataUseCase
    let credentialGenerator = CredentialGeneratorProtocolSpy()
    self.credentialGenerator = credentialGenerator
    let credentialRepository = CredentialRepositoryProtocolSpy()
    self.credentialRepository = credentialRepository
    let checkAndUpdateCredentialStatusUseCase = CheckAndUpdateCredentialStatusUseCaseProtocolSpy()
    self.checkAndUpdateCredentialStatusUseCase = checkAndUpdateCredentialStatusUseCase
    let credentialKeyRepository = CredentialKeyRepositoryProtocolSpy()
    self.credentialKeyRepository = credentialKeyRepository
    let issuanceDPoPKeyRepository = IssuanceDPoPKeyRepositoryProtocolSpy()
    self.issuanceDPoPKeyRepository = issuanceDPoPKeyRepository
    let mapCredentialsToKeyBindingsUseCase = MapCredentialsToKeyBindingsUseCaseProtocolSpy()
    self.mapCredentialsToKeyBindingsUseCase = mapCredentialsToKeyBindingsUseCase
    let keyBindingGenerator = KeyBindingGeneratorProtocolSpy()
    self.keyBindingGenerator = keyBindingGenerator
    let trustStatementValidator = TrustStatementValidatorProtocolSpy<IdentityTrustStatementJWT>()
    self.trustStatementValidator = trustStatementValidator
    let actorIdentityValidator = ActorIdentityValidatorProtocolSpy()
    self.actorIdentityValidator = actorIdentityValidator
    mockCredentialKeyBinding = try? KeyBinding(
      id: UUID(uuidString: mockHolderBindings.first!.keyPair.identifier)!,
      algorithm: "ES256",
      bindingType: .software,
      publicKey: mockHolderBindings.first?.keyPair.publicKey?.toData(),
      privateKey: mockHolderBindings.first?.keyPair.privateKey.toData())

    Container.shared.fetchMetadataUseCase.register { fetchMetadataUseCase }
    Container.shared.holderBindingsGenerator.register { holderBindingsGenerator }
    Container.shared.fetchAnyVerifiableCredentialUseCase.register { fetchAnyVerifiableCredentialUseCase }
    Container.shared.fetchVcMetadataUseCase.register { fetchVcMetadataUseCase }
    Container.shared.credentialGenerator.register { credentialGenerator }
    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.checkAndUpdateCredentialStatusUseCase.register { checkAndUpdateCredentialStatusUseCase }
    Container.shared.credentialKeyRepository.register { credentialKeyRepository }
    Container.shared.issuanceDPoPKeyRepository.register { issuanceDPoPKeyRepository }
    Container.shared.mapCredentialsToKeyBindingsUseCase.register { mapCredentialsToKeyBindingsUseCase }
    Container.shared.keyBindingGenerator.register { keyBindingGenerator }
    Container.shared.trustStatementValidator.register { trustStatementValidator }
    Container.shared.actorIdentityValidator.register { actorIdentityValidator }
    Container.shared.trustEnvironmentDidRegex.register { #/^did:tdw:mock=:mock\.swiyu\.admin\.ch:.*/# }

  }

  private func success() {
    fetchMetadataUseCase.callAsFunctionForReturnValue = Self.metadataJws
    holderBindingsGenerator.callAsFunctionBatchSizeProofTypesReturnValue = mockHolderBindings
    fetchAnyVerifiableCredentialUseCase.callAsFunctionFromMetadataWrapperHolderBindingsTransactionCodeReturnValue = FetchAnyCredentialResult(
      credentials: .credential([anyCredential]),
      accessToken: mockAccessToken,
      tokenType: .bearer,
      refreshToken: nil)
    fetchVcMetadataUseCase.executeMetadataReturnValue = (rawVcSchemaMock, rawOcaBundleMock)
    fetchVcMetadataUseCase.executeAnyCredentialReturnValue = (rawVcSchemaMock, rawOcaBundleMock)
    keyBindingGenerator.generateFromClosure = { keyPair in
      guard let keyPair else { return nil }
      return try KeyBinding(
        id: UUID(uuidString: keyPair.identifier)!,
        algorithm: keyPair.algorithm.rawValue,
        bindingType: keyPair.options?.contains(.secureEnclave) == true ? .hardware : .software,
        publicKey: keyPair.publicKey?.toData(),
        privateKey: keyPair.privateKey.toData())
    }
    let mappedCredential = CredentialWithKeyBinding(credential: anyCredential, keyBinding: mockCredentialKeyBinding)
    mapCredentialsToKeyBindingsUseCase.callAsFunctionCredentialsKeyPairsReturnValue = [mappedCredential]
    credentialGenerator.generateForRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReturnValue = generatedCredential
    credentialRepository.createVerifiableCredentialReturnValue = repositoryCredential
    checkAndUpdateCredentialStatusUseCase.callAsFunctionForReturnValue = updatedCredential
    credentialGenerator.generateDeferredKeyBindingsRawOcaBundleRawVcSchemaMetadataWrapperAuthenticationReturnValue = DeferredCredential(
      transactionId: mockDeferredCredentialRequest.transactionId,
      endpoint: mockDeferredCredentialRequest.endpoint,
      format: mockDeferredCredentialRequest.format,
      issuerUrl: Self.metadataJws.payload.credentialIssuerMetadata.credentialIssuer,
      authentication: CredentialAuthentication(
        accessToken: mockDeferredCredentialRequest.accessToken.accessToken,
        tokenType: mockDeferredCredentialRequest.accessToken.tokenType,
        refreshToken: mockDeferredCredentialRequest.accessToken.refreshToken))
  }
}
