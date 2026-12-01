import FactoryKit
import FactoryTesting
import Testing
@testable import BITAppAttestation
@testable import BITAppAuth
@testable import BITEIDRequest
@testable import BITLocalAuthentication
@testable import BITNetworking
@testable import BITTestingCore
@testable import BITVault

// MARK: - ValidateDeviceSecurityRequirementsUseCaseTests

@Suite(.container)
struct ValidateDeviceSecurityRequirementsUseCaseTests {

  // MARK: Lifecycle

  init() {
    let clientAttestationRepository = ClientAttestationRepositoryProtocolSpy()
    clientAttestationRepository.getUsingReturnValue = mockClientAttestation
    self.clientAttestationRepository = clientAttestationRepository

    let attestationServiceRepository = AttestationServiceRepositoryProtocolSpy()
    attestationServiceRepository.fetchKeyAttestationBodyClientAttestationReturnValue = mockKeyAttestation
    self.attestationServiceRepository = attestationServiceRepository

    let appAttestationKeyRepository = AppAttestationKeyRepositoryProtocolSpy()
    appAttestationKeyRepository.createForWithReturnValue = mockKeyPair
    self.appAttestationKeyRepository = appAttestationKeyRepository

    let keyAttestationValidator = KeyAttestationValidatorProtocolSpy()
    keyAttestationValidator.callAsFunctionKeyPairWithReturnValue = true
    self.keyAttestationValidator = keyAttestationValidator

    let validateAttestationsUseCase = ValidateAttestationsUseCaseProtocolSpy()
    self.validateAttestationsUseCase = validateAttestationsUseCase

    userContext.localizedReason = mockReason

    Container.shared.clientAttestationRepository.register { clientAttestationRepository }
    Container.shared.attestationServiceRepository.register { attestationServiceRepository }
    Container.shared.validateAttestationsUseCase.register { validateAttestationsUseCase }
    Container.shared.appAttestationKeyRepository.register { appAttestationKeyRepository }
    Container.shared.keyAttestationValidator.register { keyAttestationValidator }

    useCase = ValidateDeviceSecurityRequirementsUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_callsCount() async throws {
    try await useCase(userContext)

    #expect(clientAttestationRepository.getUsingCallsCount == 1)
    #expect(appAttestationKeyRepository.createForWithCallsCount == 1)
    #expect(attestationServiceRepository.fetchKeyAttestationBodyClientAttestationCallsCount == 1)
    #expect(keyAttestationValidator.callAsFunctionKeyPairWithCallsCount == 1)
    #expect(validateAttestationsUseCase.executeClientAttestationKeyAttestationCallsCount == 1)
  }

  @Test
  func callAsFunction_success_receivedArguments() async throws {
    try await useCase(userContext)

    #expect(appAttestationKeyRepository.createForWithReceivedArguments?.context.localizedReason == mockReason)
    #expect(attestationServiceRepository.fetchKeyAttestationBodyClientAttestationReceivedArguments?.clientAttestation == mockClientAttestation)
    #expect(keyAttestationValidator.callAsFunctionKeyPairWithReceivedArguments?.keyPair == mockKeyPair)
    #expect(validateAttestationsUseCase.executeClientAttestationKeyAttestationReceivedArguments?.keyAttestation == mockKeyAttestation)
    #expect(validateAttestationsUseCase.executeClientAttestationKeyAttestationReceivedArguments?.clientAttestation == mockClientAttestation)
  }

  @Test
  func callAsFunction_clientAttestationThrows_throws() async throws {
    clientAttestationRepository.getUsingThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_invalidClientAttestation_throws() async throws {
    clientAttestationRepository.getUsingThrowableError = AttestationServiceRepositoryError.invalidClientAttestation

    await #expect(throws: ValidateDeviceSecurityRequirementsUseCaseError.invalidClientAttestation) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_clientAttestationThrowsNetworkError_throws() async throws {
    clientAttestationRepository.getUsingThrowableError = NetworkError(status: .badRequest)

    await #expect(throws: ValidateDeviceSecurityRequirementsUseCaseError.networkError) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_clientAttestationThrowsTimeout_throwsAttestationTimeout() async throws {
    clientAttestationRepository.getUsingThrowableError = AttestationServiceRepositoryError.timeout

    await #expect(throws: ValidateDeviceSecurityRequirementsUseCaseError.attestationTimeout) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_withDisabledClientAttestationRepository_throwsAttestationServiceDeactivated() async throws {
    Container.shared.clientAttestationRepository.register { DisabledClientAttestationRepository() }
    let useCase = ValidateDeviceSecurityRequirementsUseCase()

    await #expect(throws: ValidateDeviceSecurityRequirementsUseCaseError.attestationServiceDeactivated) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_keyRepositoryThrows_throws() async throws {
    appAttestationKeyRepository.createForWithThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_keyAttestationThrows_throws() async throws {
    attestationServiceRepository.fetchKeyAttestationBodyClientAttestationThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_keyAttestationThrowsServiceDeactivated_throwsAttestationServiceDeactivated() async throws {
    attestationServiceRepository.fetchKeyAttestationBodyClientAttestationThrowableError = AttestationServiceRepositoryError.serviceDeactivated

    await #expect(throws: ValidateDeviceSecurityRequirementsUseCaseError.attestationServiceDeactivated) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_validateThrows_throws() async throws {
    validateAttestationsUseCase.executeClientAttestationKeyAttestationThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_invalidKeyAttestation_throws() async throws {
    keyAttestationValidator.callAsFunctionKeyPairWithReturnValue = false

    await #expect(throws: ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_keyAttestationThrowsInvalidKeyAttestation_throwsInvalidKeyAttestation() async throws {
    attestationServiceRepository.fetchKeyAttestationBodyClientAttestationThrowableError = AttestationServiceRepositoryError.invalidKeyAttestation

    await #expect(throws: ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_validateThrowsInvalidClientAttestation_throwsInvalidClientAttestation() async throws {
    validateAttestationsUseCase.executeClientAttestationKeyAttestationThrowableError = SIDRepositoryError.invalidClientAttestation

    await #expect(throws: ValidateDeviceSecurityRequirementsUseCaseError.invalidClientAttestation) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_validateThrowsInvalidKeyAttestation_throwsInvalidKeyAttestation() async throws {
    validateAttestationsUseCase.executeClientAttestationKeyAttestationThrowableError = SIDRepositoryError.invalidKeyAttestation

    await #expect(throws: ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_validateThrowsInsufficientKeyStorageResistance_throwsInsufficientKeyStorageResistance() async throws {
    validateAttestationsUseCase.executeClientAttestationKeyAttestationThrowableError = SIDRepositoryError.insufficientKeyStorageResistance

    await #expect(throws: ValidateDeviceSecurityRequirementsUseCaseError.insufficientKeyStorageResistance) {
      try await useCase(userContext)
    }
  }

  @Test
  func callAsFunction_validateThrowsUnknownError_rethrows() async throws {
    validateAttestationsUseCase.executeClientAttestationKeyAttestationThrowableError = SIDRepositoryError.unknownError

    await #expect(throws: SIDRepositoryError.unknownError) {
      try await useCase(userContext)
    }
  }

  // MARK: Private

  private let mockClientAttestation = ClientAttestationJWT.Mock.sample
  private let mockKeyAttestation = KeyAttestationJWT.Mock.sample
  private let mockKeyPair = VaultKeyPair.Mock.ES256
  private let mockReason = "mockReason"

  private let useCase: ValidateDeviceSecurityRequirementsUseCase
  private let userContext = LAContextProtocolSpy()
  private let clientAttestationRepository: ClientAttestationRepositoryProtocolSpy
  private let attestationServiceRepository: AttestationServiceRepositoryProtocolSpy
  private let validateAttestationsUseCase: ValidateAttestationsUseCaseProtocolSpy
  private let appAttestationKeyRepository: AppAttestationKeyRepositoryProtocolSpy
  private let keyAttestationValidator: KeyAttestationValidatorProtocolSpy
}
