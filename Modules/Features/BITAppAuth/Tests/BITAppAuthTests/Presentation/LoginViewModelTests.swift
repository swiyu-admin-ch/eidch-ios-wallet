import BITCore
import BITL10n
import BITNetworking
import Combine
import FactoryKit
import Foundation
import Testing
@testable import BITAnalytics
@testable import BITAppAuth
@testable import BITAppInfo
@testable import BITEntities
@testable import BITTestingCore

// MARK: - LoginViewModelTests

@Suite(.serialized, .container)
@MainActor
final class LoginViewModelTests {

  // MARK: Lifecycle

  init() {
    Container.shared.reset()

    mockGetBiometricStateUseCase = GetBiometricStateUseCaseProtocolSpy()
    mockLoginPinCodeUseCase = LoginPinCodeUseCaseProtocolSpy()
    mockLoginBiometricUseCase = LoginBiometricUseCaseProtocolSpy()
    mockGetUniquePassphraseUseCase = GetUniquePassphraseUseCaseProtocolSpy()
    mockRequestBiometricAuthUseCase = RequestBiometricAuthUseCaseProtocolSpy()
    mockIsBiometricInvalidatedUseCase = IsBiometricInvalidatedUseCaseProtocolSpy()
    mockGetBiometricTypeUseCase = GetBiometricTypeUseCaseProtocolSpy()
    mockLockWalletUseCase = LockWalletUseCaseProtocolSpy()
    mockUnlockWalletUseCase = UnlockWalletUseCaseProtocolSpy()
    mockGetLockedWalletTimeLeftUseCase = GetLockedWalletTimeLeftUseCaseProtocolSpy()
    mockGetLoginAttemptCounterUseCase = GetLoginAttemptCounterUseCaseProtocolSpy()
    mockRegisterLoginAttemptUseCase = RegisterLoginAttemptUseCaseProtocolSpy()
    mockResetLoginAttemptCounterUseCase = ResetLoginAttemptCounterUseCaseProtocolSpy()
    mockFetchVersionEnforcementUseCase = FetchVersionEnforcementUseCaseProtocolSpy()

    mockGetBiometricStateUseCase.callAsFunctionReturnValue = .disabled
    mockIsBiometricInvalidatedUseCase.callAsFunctionReturnValue = false
    mockGetBiometricTypeUseCase.callAsFunctionReturnValue = .faceID

    mockGetLoginAttemptCounterUseCase.callAsFunctionKindReturnValue = 0
    mockFetchVersionEnforcementUseCase.callAsFunctionReturnValue = nil

    let mockUseCases = LoginUseCasesProtocolSpy()
    self.mockUseCases = mockUseCases
    mockUseCases.getBiometricStateUseCase = mockGetBiometricStateUseCase
    mockUseCases.loginPinCode = mockLoginPinCodeUseCase
    mockUseCases.loginBiometric = mockLoginBiometricUseCase
    mockUseCases.getUniquePassphraseUseCase = mockGetUniquePassphraseUseCase
    mockUseCases.requestBiometricAuthUseCase = mockRequestBiometricAuthUseCase
    mockUseCases.isBiometricInvalidatedUseCase = mockIsBiometricInvalidatedUseCase
    mockUseCases.getBiometricTypeUseCase = mockGetBiometricTypeUseCase
    mockUseCases.lockWalletUseCase = mockLockWalletUseCase
    mockUseCases.getLockedWalletTimeLeftUseCase = mockGetLockedWalletTimeLeftUseCase
    mockUseCases.unlockWalletUseCase = mockUnlockWalletUseCase
    mockUseCases.getLoginAttemptCounterUseCase = mockGetLoginAttemptCounterUseCase
    mockUseCases.registerLoginAttemptUseCase = mockRegisterLoginAttemptUseCase
    mockUseCases.resetLoginAttemptCounterUseCase = mockResetLoginAttemptCounterUseCase
    mockUseCases.fetchVersionEnforcementUseCase = mockFetchVersionEnforcementUseCase

    let mockWarmDatabaseUseCase = WarmDatabaseUseCaseProtocolSpy()
    let mockAnalytics = AnalyticsProtocolSpy()
    self.mockWarmDatabaseUseCase = mockWarmDatabaseUseCase
    self.mockAnalytics = mockAnalytics

    mockRouter = LoginRouterMock()
    Container.shared.loginUseCases.register { mockUseCases }
    Container.shared.warmDatabaseUseCase.register { mockWarmDatabaseUseCase }
    Container.shared.analytics.register { mockAnalytics }
  }

  deinit {
    Container.shared.reset()
  }

  // MARK: Internal

  let inputPinCode = "123456"

  @Test
  func loginProductionValues() {
    let expectedAttemptNumber = 5
    let expectedLockDelay: TimeInterval = 60 * 5
    let expectedPinCodeSize = 6

    let attemptNumber = Container.shared.attemptsLimit()
    let lockDelay = Container.shared.lockDelay()
    let pinCodeSize = Container.shared.pinCodeSize()

    #expect(attemptNumber == expectedAttemptNumber)
    #expect(lockDelay == expectedLockDelay)
    #expect(pinCodeSize == expectedPinCodeSize)
  }

  @Test
  func initialData_withBiometricsTypeNone() {
    mockGetBiometricStateUseCase.callAsFunctionReturnValue = .enabled
    mockGetBiometricTypeUseCase.callAsFunctionReturnValue = BiometricType.none

    viewModel = LoginViewModel(mode: .login(mockRouter))
    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.inputFieldMessage == nil)
    #expect(viewModel.attempts == 0)
    #expect(viewModel.isBiometricAuthenticationAvailable)
    #expect(!viewModel.isBiometricTriggered)
    #expect(!viewModel.isLocked)
    #expect(viewModel.countdown == nil)
    #expect(viewModel.timeLeft == nil)

    #expect(viewModel.state == .loginPassword)
    #expect(viewModel.biometricType == BiometricType.none)

    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCalled)
    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCallsCount == 2)

    #expect(!mockRegisterLoginAttemptUseCase.callAsFunctionKindCalled)
    #expect(!mockResetLoginAttemptCounterUseCase.callAsFunctionCalled)
    #expect(!mockResetLoginAttemptCounterUseCase.callAsFunctionKindCalled)
    #expect(!mockLockWalletUseCase.callAsFunctionCalled)
  }

  @Test
  func initialData_withBiometricsAvailable() {
    mockGetBiometricStateUseCase.callAsFunctionReturnValue = .enabled

    viewModel = LoginViewModel(mode: .login(mockRouter))
    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.inputFieldMessage == nil)
    #expect(viewModel.attempts == 0)
    #expect(viewModel.isBiometricAuthenticationAvailable)
    #expect(!viewModel.isBiometricTriggered)
    #expect(!viewModel.isLocked)
    #expect(viewModel.countdown == nil)
    #expect(viewModel.timeLeft == nil)

    #expect(viewModel.state == .loginBiometrics)

    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCalled)
    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCallsCount == 2)

    #expect(!mockRegisterLoginAttemptUseCase.callAsFunctionKindCalled)
    #expect(!mockResetLoginAttemptCounterUseCase.callAsFunctionCalled)
    #expect(!mockResetLoginAttemptCounterUseCase.callAsFunctionKindCalled)
    #expect(!mockLockWalletUseCase.callAsFunctionCalled)

    #expect(mockIsBiometricInvalidatedUseCase.callAsFunctionCallsCount == 1)
    #expect(mockGetBiometricStateUseCase.callAsFunctionCallsCount == 1)
  }

  @Test
  func initLockWithExceededAttempts() {
    let attemptLimit = 2
    mockGetLoginAttemptCounterUseCase.callAsFunctionKindReturnValue = attemptLimit
    mockGetLockedWalletTimeLeftUseCase.callAsFunctionReturnValue = 10
    viewModel = LoginViewModel(mode: .login(mockRouter))

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.inputFieldMessage == nil)
    #expect(viewModel.attempts == attemptLimit)
    #expect(!viewModel.isBiometricAuthenticationAvailable)
    #expect(!viewModel.isBiometricTriggered)
    #expect(viewModel.isLocked)
    #expect(viewModel.countdown != nil)
    #expect(viewModel.timeLeft != nil)

    #expect(viewModel.state == .locked)

    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCalled)
    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCallsCount == 2)
    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindReceivedInvocations == [.appPin, .biometric])
    #expect(!mockRegisterLoginAttemptUseCase.callAsFunctionKindCalled)
    #expect(!mockResetLoginAttemptCounterUseCase.callAsFunctionCalled)
    #expect(!mockResetLoginAttemptCounterUseCase.callAsFunctionKindCalled)
    #expect(!mockLockWalletUseCase.callAsFunctionCalled)
    #expect(!mockFetchVersionEnforcementUseCase.callAsFunctionCalled)
  }

  @Test
  func initLockWithExceededAttemptsButLockTimeIsDone() {
    let attemptLimit = 2
    mockGetLoginAttemptCounterUseCase.callAsFunctionKindReturnValue = attemptLimit
    mockGetLockedWalletTimeLeftUseCase.callAsFunctionReturnValue = -10

    Container.shared.attemptsLimit.register { attemptLimit }
    viewModel = LoginViewModel(mode: .login(mockRouter))

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.inputFieldMessage == nil)
    #expect(viewModel.attempts == 0)
    #expect(!viewModel.isBiometricAuthenticationAvailable)
    #expect(!viewModel.isBiometricTriggered)
    #expect(!viewModel.isLocked)
    #expect(viewModel.countdown == nil)
    #expect(viewModel.timeLeft == nil)

    #expect(viewModel.state == .loginPassword)

    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCalled)
    // 2 call in the configure
    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCallsCount == 2)

    #expect(!mockRegisterLoginAttemptUseCase.callAsFunctionKindCalled)
    #expect(mockResetLoginAttemptCounterUseCase.callAsFunctionCalled)
    #expect(!mockLockWalletUseCase.callAsFunctionCalled)
    #expect(!mockFetchVersionEnforcementUseCase.callAsFunctionCalled)
  }

  @Test
  func init_getLoginAttemptsThrows_logsErrors() {
    mockGetLoginAttemptCounterUseCase.callAsFunctionKindThrowableError = TestingError.error

    viewModel = LoginViewModel(mode: .login(mockRouter))

    #expect(viewModel.attempts == 0)
    #expect(viewModel.biometricAttempts == 0)

    #expect(mockAnalytics.logErrorEventCallsCount == 2)

    assertAnalyticsEvent {
      if case .couldNotGetLoginAttemptCounter = $0 { true } else { false }
    }
    assertAnalyticsEvent(index: 1) {
      if case .couldNotGetLoginAttemptCounter = $0 { true } else { false }
    }
  }

  @Test
  func restartTimerAfterRebootWithTooManyAttempts() {
    let attemptLimit = 2
    let lockDelay: TimeInterval = 10
    mockGetLoginAttemptCounterUseCase.callAsFunctionKindReturnValue = attemptLimit
    mockGetLockedWalletTimeLeftUseCase.callAsFunctionClosure = {
      self.mockGetLockedWalletTimeLeftUseCase.callAsFunctionCallsCount == 1 ? 100000 : lockDelay
      // 100000 simulates a reboot value. So the first call on getLockedWallet (in configure will return 100000 aka a reboot)
    }

    Container.shared.attemptsLimit.register { attemptLimit }
    viewModel = LoginViewModel(mode: .login(mockRouter))

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.inputFieldMessage == nil)
    #expect(viewModel.attempts == attemptLimit)
    #expect(!viewModel.isBiometricAuthenticationAvailable)
    #expect(!viewModel.isBiometricTriggered)
    #expect(viewModel.isLocked)
    #expect(viewModel.countdown != nil)
    #expect(viewModel.countdown == lockDelay)

    #expect(viewModel.state == .locked)

    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCalled)
    // 2 call in the configure
    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCallsCount == 2)

    #expect(!mockRegisterLoginAttemptUseCase.callAsFunctionKindCalled)
    #expect(!mockResetLoginAttemptCounterUseCase.callAsFunctionCalled)
    #expect(mockLockWalletUseCase.callAsFunctionCalled)
  }

  @Test
  func restartTimerAfterReboot() {
    let attemptLimit = 2
    let lockDelay: TimeInterval = 10
    mockGetLoginAttemptCounterUseCase.callAsFunctionKindReturnValue = attemptLimit
    mockGetLockedWalletTimeLeftUseCase.callAsFunctionClosure = {
      self.mockGetLockedWalletTimeLeftUseCase.callAsFunctionCallsCount == 1 ? 100000 : lockDelay
      // 100000 simulates a reboot value. So the first call on getLockedWallet (in configure will return 100000 aka a reboot)
    }

    Container.shared.attemptsLimit.register { attemptLimit }
    Container.shared.lockDelay.register { lockDelay }
    viewModel = LoginViewModel(mode: .login(mockRouter))

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.inputFieldMessage == nil)
    #expect(viewModel.attempts == attemptLimit)
    #expect(!viewModel.isBiometricAuthenticationAvailable)
    #expect(!viewModel.isBiometricTriggered)
    #expect(viewModel.isLocked)
    #expect(viewModel.countdown != nil)
    #expect(viewModel.countdown == lockDelay)

    #expect(viewModel.state == .locked)

    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCalled)
    // 2 call in the configure
    #expect(mockGetLoginAttemptCounterUseCase.callAsFunctionKindCallsCount == 2)

    #expect(!mockRegisterLoginAttemptUseCase.callAsFunctionKindCalled)
    #expect(!mockResetLoginAttemptCounterUseCase.callAsFunctionCalled)
    #expect(mockLockWalletUseCase.callAsFunctionCalled)
  }

  @Test
  func pinCodeHappyPath() async {
    viewModel = LoginViewModel(mode: .login(mockRouter))
    viewModel.pinCode = inputPinCode

    #expect(!viewModel.pinCode.isEmpty)
    #expect(viewModel.attempts == 0)
    #expect(!mockRouter.closeCalled)

    viewModel.pinCodeAuthentication()

    #expect(viewModel.state == .authenticated)

    try? await Task.sleep(nanoseconds: 100_000_000)

    #expect(viewModel.pinCode.isEmpty)

    #expect(!viewModel.isBiometricAuthenticationAvailable)
    #expect(!mockIsBiometricInvalidatedUseCase.callAsFunctionCalled)
    #expect(mockLoginPinCodeUseCase.callAsFunctionFromCalled)
    #expect(mockLoginPinCodeUseCase.callAsFunctionFromCallsCount == 1)
    #expect(!mockLoginBiometricUseCase.callAsFunctionCalled)
    #expect(mockGetBiometricStateUseCase.callAsFunctionCallsCount == 1)
    #expect(!mockRegisterLoginAttemptUseCase.callAsFunctionKindCalled)
    #expect(mockFetchVersionEnforcementUseCase.callAsFunctionCalled)
    #expect(mockWarmDatabaseUseCase.callAsFunctionCallsCount == 1)
  }

  @Test
  func successfulLogin_resetAttemptsThrows_logsError() {
    mockResetLoginAttemptCounterUseCase.callAsFunctionThrowableError = TestingError.error
    viewModel = LoginViewModel(mode: .login(mockRouter))

    viewModel.pinCode = inputPinCode
    viewModel.pinCodeAuthentication()

    assertAnalyticsEvent {
      if case .couldNotResetLoginAttemptCounter = $0 { true } else { false }
    }
  }

  @Test
  func successfulLogin_unlockThrows_logsError() {
    mockUnlockWalletUseCase.callAsFunctionThrowableError = TestingError.error
    viewModel = LoginViewModel(mode: .login(mockRouter))

    viewModel.pinCode = inputPinCode
    viewModel.pinCodeAuthentication()

    assertAnalyticsEvent {
      if case .couldNotUnlockWallet = $0 { true } else { false }
    }
  }

  @Test
  func pinCodeAttemptFailure() async throws {
    mockRegisterLoginAttemptUseCase.callAsFunctionKindReturnValue = 1
    Container.shared.lockDelay.register { 0 }
    let viewModel = LoginViewModel(mode: .login(mockRouter))

    await attemptWithFailure(viewModel: viewModel)

    let event = try #require(mockAnalytics.logErrorEventReceivedErrorEvent as? AppErrorEvent)
    let expectedMessage = L10n.tkGlobalPasswordInputErrorIncorrect(4, " (\(event.displayCode))")
    #expect(viewModel.inputFieldMessage == expectedMessage)
    #expect(!mockWarmDatabaseUseCase.callAsFunctionCalled)
  }

  @Test
  func pinCodeAttemptFailure_thenSuccess() async {
    mockRegisterLoginAttemptUseCase.callAsFunctionKindReturnValue = 1
    mockGetLoginAttemptCounterUseCase.callAsFunctionKindReturnValue = 1
    let viewModel = LoginViewModel(mode: .login(mockRouter))

    await attemptWithFailure(viewModel: viewModel)

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.attempts == 1)

    mockLoginPinCodeUseCase.callAsFunctionFromThrowableError = nil

    viewModel.pinCode = inputPinCode

    viewModel.pinCodeAuthentication()

    try? await Task.sleep(nanoseconds: 100_000_000)

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.attempts == 0)
    #expect(!mockRouter.closeCalled)
    #expect(mockRouter.closeWithCompletionCalled)
    #expect(!viewModel.isBiometricAuthenticationAvailable)

    #expect(!mockIsBiometricInvalidatedUseCase.callAsFunctionCalled)
    #expect(mockLoginPinCodeUseCase.callAsFunctionFromCalled)
    #expect(mockLoginPinCodeUseCase.callAsFunctionFromCallsCount == 2)
    #expect(!mockLoginBiometricUseCase.callAsFunctionCalled)
    #expect(mockGetBiometricStateUseCase.callAsFunctionCallsCount == 1)
  }

  @Test
  func pinCodeFailure_registerAttemptThrows_logsError() {
    mockLoginPinCodeUseCase.callAsFunctionFromThrowableError = TestingError.error
    mockRegisterLoginAttemptUseCase.callAsFunctionKindThrowableError = TestingError.error
    viewModel = LoginViewModel(mode: .login(mockRouter))
    viewModel.pinCode = inputPinCode

    viewModel.pinCodeAuthentication()

    #expect(viewModel.attempts == 1)

    assertAnalyticsEvent(index: 1) {
      if case .couldNotRegisterLoginAttempt = $0 { true } else { false }
    }
  }

  @Test
  func biometricAuthHappyPath() async {
    mockGetBiometricStateUseCase.callAsFunctionReturnValue = .enabled
    mockIsBiometricInvalidatedUseCase.callAsFunctionReturnValue = false

    viewModel = LoginViewModel(mode: .login(mockRouter))
    await viewModel.promptBiometricAuthentication()

    try? await Task.sleep(nanoseconds: 200_000_000)

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.attempts == 0)
    #expect(!mockRouter.closeCalled)
    #expect(viewModel.isBiometricAuthenticationAvailable)
    #expect(!viewModel.isBiometricTriggered)

    #expect(mockGetBiometricStateUseCase.callAsFunctionCalled)
    #expect(mockIsBiometricInvalidatedUseCase.callAsFunctionCalled)
    #expect(!mockLoginPinCodeUseCase.callAsFunctionFromCalled)
    #expect(mockLoginBiometricUseCase.callAsFunctionCalled)
    #expect(mockLoginBiometricUseCase.callAsFunctionCallsCount == 1) // because of the configure in init
    #expect(mockFetchVersionEnforcementUseCase.callAsFunctionCalled)
  }

  @Test
  func biometricAttemptFailure_deviceHasBiometric() async {
    mockGetBiometricStateUseCase.callAsFunctionReturnValue = .declined
    mockIsBiometricInvalidatedUseCase.callAsFunctionReturnValue = false

    viewModel = LoginViewModel(mode: .login(mockRouter))
    await viewModel.promptBiometricAuthentication()

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.attempts == 0)
    #expect(!mockRouter.closeCalled)
    #expect(!viewModel.isBiometricAuthenticationAvailable)

    #expect(!mockIsBiometricInvalidatedUseCase.callAsFunctionCalled)
    #expect(!mockLoginPinCodeUseCase.callAsFunctionFromCalled)
    #expect(!mockLoginBiometricUseCase.callAsFunctionCalled)
  }

  @Test
  func biometricAttemptFailure_biometricNotAllowed() async {
    mockGetBiometricStateUseCase.callAsFunctionReturnValue = .disabled
    mockIsBiometricInvalidatedUseCase.callAsFunctionReturnValue = false

    viewModel = LoginViewModel(mode: .login(mockRouter))
    await viewModel.promptBiometricAuthentication()

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.attempts == 0)
    #expect(!mockRouter.closeCalled)
    #expect(!viewModel.isBiometricAuthenticationAvailable)

    #expect(mockGetBiometricStateUseCase.callAsFunctionCalled)
    #expect(!mockLoginPinCodeUseCase.callAsFunctionFromCalled)
    #expect(!mockLoginBiometricUseCase.callAsFunctionCalled)
  }

  @Test
  func biometricAttemptFailure() async {
    mockGetBiometricStateUseCase.callAsFunctionReturnValue = .enabled
    mockIsBiometricInvalidatedUseCase.callAsFunctionReturnValue = false
    mockLoginBiometricUseCase.callAsFunctionThrowableError = TestingError.error
    mockRegisterLoginAttemptUseCase.callAsFunctionKindReturnValue = 1

    viewModel = LoginViewModel(mode: .login(mockRouter))
    await viewModel.promptBiometricAuthentication()

    try? await Task.sleep(nanoseconds: 1_000_000_000)

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.attempts == 0)
    #expect(viewModel.biometricAttempts == 1)
    #expect(!mockRouter.closeCalled)
    #expect(viewModel.isBiometricAuthenticationAvailable)
    #expect(!viewModel.isBiometricTriggered)

    #expect(mockGetBiometricStateUseCase.callAsFunctionCalled)
    #expect(mockIsBiometricInvalidatedUseCase.callAsFunctionCalled)
    #expect(mockLoginBiometricUseCase.callAsFunctionCalled)
    #expect(!mockLoginPinCodeUseCase.callAsFunctionFromCalled)
    #expect(mockRegisterLoginAttemptUseCase.callAsFunctionKindCalled)
    #expect(mockRegisterLoginAttemptUseCase.callAsFunctionKindCallsCount == 1)
  }

  @Test
  func lockedStateAfterMaxAttempts() async throws {
    let maxAttempts = 3
    let delay: TimeInterval = 5
    await lockedState(maxAttempts: maxAttempts, delay: delay)

    let event = try #require(mockAnalytics.logErrorEventReceivedErrorEvent as? AppErrorEvent)
    #expect(viewModel.timeLeft?.hasSuffix(" (\(event.displayCode))") == true)
    #expect(mockLockWalletUseCase.callAsFunctionCalled)
    #expect(mockLockWalletUseCase.callAsFunctionCallsCount == 1)
    #expect(viewModel.isLocked)
    #expect(viewModel.biometricAttempts == 0)
    #expect(viewModel.attempts == maxAttempts)
    #expect(mockRegisterLoginAttemptUseCase.callAsFunctionKindCallsCount == maxAttempts)
  }

  @Test
  func lockedStateAfterMoreAttempts() async {
    let maxAttempts = 5
    let delay: TimeInterval = 5
    await lockedState(maxAttempts: maxAttempts, delay: delay)

    #expect(viewModel.isLocked)
    #expect(viewModel.biometricAttempts == 0)
    #expect(viewModel.attempts == maxAttempts)

    #expect(mockLockWalletUseCase.callAsFunctionCalled)
    #expect(mockLockWalletUseCase.callAsFunctionCallsCount == 1)
    #expect(mockGetLockedWalletTimeLeftUseCase.callAsFunctionCalled)
    #expect(mockGetLockedWalletTimeLeftUseCase.callAsFunctionCallsCount == 2)
    #expect(!mockUnlockWalletUseCase.callAsFunctionCalled)
  }

  @Test
  func willEnterForeground_whenNotLocked_keepsPinCode() async {
    viewModel = LoginViewModel(mode: .login(mockRouter), state: .loginPassword)
    viewModel.pinCode = inputPinCode
    let timeLeftCallsCount = mockGetLockedWalletTimeLeftUseCase.callAsFunctionCallsCount

    NotificationCenter.default.post(name: .willEnterForeground, object: nil)
    await Task.yield()

    #expect(viewModel.state == .loginPassword)
    #expect(viewModel.pinCode == inputPinCode)
    #expect(mockGetLockedWalletTimeLeftUseCase.callAsFunctionCallsCount == timeLeftCallsCount)
  }

  @Test
  func lockWalletThrows_logsError() {
    Container.shared.attemptsLimit.register { 1 }

    mockLoginPinCodeUseCase.callAsFunctionFromThrowableError = TestingError.error
    mockRegisterLoginAttemptUseCase.callAsFunctionKindReturnValue = 1
    mockLockWalletUseCase.callAsFunctionThrowableError = TestingError.error

    viewModel = LoginViewModel(mode: .login(mockRouter))

    viewModel.pinCode = inputPinCode
    viewModel.pinCodeAuthentication()

    #expect(viewModel.state == .locked)

    assertAnalyticsEvent(index: 1) {
      if case .couldNotLockWallet = $0 { true } else { false }
    }
  }

  @Test
  func biometricLoginWithVersionEnforcementBlock() async {
    mockFetchVersionEnforcementUseCase.callAsFunctionReturnValue = mockVersionEnforcement

    await biometricAuthHappyPath()

    #expect(!mockRouter.closeWithCompletionCalled)
    #expect(mockRouter.didCallversionEnforcement)
    #expect(mockFetchVersionEnforcementUseCase.callAsFunctionCalled)
    #expect(mockRouter.versionEnforcement == mockVersionEnforcement)
  }

  @Test
  func biometricLoginWithoutVersionEnforcementBlock() async {
    mockFetchVersionEnforcementUseCase.callAsFunctionReturnValue = nil

    await biometricAuthHappyPath()

    #expect(mockRouter.closeWithCompletionCalled)
    #expect(!mockRouter.didCallversionEnforcement)
    #expect(mockFetchVersionEnforcementUseCase.callAsFunctionCalled)
  }

  @Test
  func biometricFailure_registerAttemptThrows_logsError() async {
    mockGetBiometricStateUseCase.callAsFunctionReturnValue = .enabled
    mockLoginBiometricUseCase.callAsFunctionThrowableError = TestingError.error
    mockRegisterLoginAttemptUseCase.callAsFunctionKindThrowableError = TestingError.error
    viewModel = LoginViewModel(mode: .login(mockRouter))

    await viewModel.promptBiometricAuthentication()

    assertAnalyticsEvent(index: 1) {
      if case .couldNotRegisterLoginAttempt = $0 { true } else { false }
    }
  }

  @Test
  func pinLoginWithoutVersionEnforcementBlock() async {
    mockFetchVersionEnforcementUseCase.callAsFunctionReturnValue = nil

    await pinCodeHappyPath()

    #expect(mockRouter.closeWithCompletionCalled)
    #expect(!mockRouter.didCallversionEnforcement)
    #expect(mockFetchVersionEnforcementUseCase.callAsFunctionCalled)
  }

  @Test
  func pinLoginWithVersionEnforcementBlock() async {
    mockFetchVersionEnforcementUseCase.callAsFunctionReturnValue = mockVersionEnforcement

    await pinCodeHappyPath()

    #expect(!mockRouter.closeWithCompletionCalled)
    #expect(mockRouter.didCallversionEnforcement)
    #expect(mockFetchVersionEnforcementUseCase.callAsFunctionCalled)
    #expect(mockRouter.versionEnforcement == mockVersionEnforcement)
  }

  @Test
  func versionEnforcementThrows_logsError() async {
    mockFetchVersionEnforcementUseCase.callAsFunctionThrowableError = TestingError.error

    await pinCodeHappyPath()

    #expect(mockRouter.closeWithCompletionCalled)

    assertAnalyticsEvent {
      if case .couldNotFetchVersionEnforcement = $0 { true } else { false }
    }
  }

  @Test
  func didDismissVersionEnforcement() {
    viewModel = LoginViewModel(mode: .login(mockRouter))

    viewModel.didDismissVersionEnforcement()

    #expect(mockRouter.closeWithCompletionCalled)
  }

  @Test
  func confirmation_biometrics_success() async {
    mockGetBiometricStateUseCase.callAsFunctionReturnValue = .enabled
    viewModel = LoginViewModel(mode: .confirmation)

    await viewModel.authenticate()

    #expect(viewModel.state == .authenticated)
    #expect(mockRequestBiometricAuthUseCase.callAsFunctionReasonContextCallsCount == 1)
  }

  @Test
  func confirmation_biometricsError_requiresPassword() async {
    mockGetBiometricStateUseCase.callAsFunctionReturnValue = .enabled
    mockRequestBiometricAuthUseCase.callAsFunctionReasonContextThrowableError = TestingError.error
    mockRegisterLoginAttemptUseCase.callAsFunctionKindReturnValue = 1
    viewModel = LoginViewModel(mode: .confirmation)

    await viewModel.authenticate()

    #expect(viewModel.state == .loginPassword)
    #expect(mockRegisterLoginAttemptUseCase.callAsFunctionKindReceivedKind == .biometric)
  }

  @Test
  func confirmation_withoutBiometrics_validatesPassword() async {
    mockGetUniquePassphraseUseCase.callAsFunctionFromReturnValue = Data([1, 2, 3])
    viewModel = LoginViewModel(mode: .confirmation)

    await viewModel.authenticate()

    #expect(viewModel.state == .loginPassword)
    #expect(!mockRequestBiometricAuthUseCase.callAsFunctionReasonContextCalled)

    viewModel.pinCode = inputPinCode
    viewModel.pinCodeAuthentication()

    #expect(viewModel.state == .authenticated)
    #expect(mockGetUniquePassphraseUseCase.callAsFunctionFromReceivedPinCode == inputPinCode)
  }

  @Test
  func confirmation_invalidPassword_countsAttempts() {
    mockGetUniquePassphraseUseCase.callAsFunctionFromThrowableError = UniquePassphraseRepositoryError.missingUniquePassphrase
    mockRegisterLoginAttemptUseCase.callAsFunctionKindReturnValue = 1
    viewModel = LoginViewModel(mode: .confirmation)
    viewModel.pinCode = inputPinCode

    viewModel.pinCodeAuthentication()

    #expect(viewModel.state == .loginPassword)
    #expect(viewModel.inputFieldMessage == L10n.tkGlobalPasswordInputErrorIncorrect(4, ""))
    #expect(viewModel.attempts == 1)
  }

  // MARK: Private

  // swiftlint:disable implicitly_unwrapped_optional
  private var mockGetBiometricStateUseCase: GetBiometricStateUseCaseProtocolSpy!
  private var mockLoginPinCodeUseCase: LoginPinCodeUseCaseProtocolSpy!
  private var mockLoginBiometricUseCase: LoginBiometricUseCaseProtocolSpy!
  private var mockGetUniquePassphraseUseCase: GetUniquePassphraseUseCaseProtocolSpy!
  private var mockRequestBiometricAuthUseCase: RequestBiometricAuthUseCaseProtocolSpy!
  private var mockIsBiometricInvalidatedUseCase: IsBiometricInvalidatedUseCaseProtocolSpy!
  private var mockGetBiometricTypeUseCase: GetBiometricTypeUseCaseProtocolSpy!
  private var mockLockWalletUseCase: LockWalletUseCaseProtocolSpy!
  private var mockUnlockWalletUseCase: UnlockWalletUseCaseProtocolSpy!
  private var mockGetLockedWalletTimeLeftUseCase: GetLockedWalletTimeLeftUseCaseProtocolSpy!
  private var mockGetLoginAttemptCounterUseCase: GetLoginAttemptCounterUseCaseProtocolSpy!
  private var mockRegisterLoginAttemptUseCase: RegisterLoginAttemptUseCaseProtocolSpy!
  private var mockResetLoginAttemptCounterUseCase: ResetLoginAttemptCounterUseCaseProtocolSpy!
  private var mockFetchVersionEnforcementUseCase: FetchVersionEnforcementUseCaseProtocolSpy!
  private var mockUseCases: LoginUseCasesProtocolSpy!
  private var mockWarmDatabaseUseCase: WarmDatabaseUseCaseProtocolSpy!
  private var mockAnalytics: AnalyticsProtocolSpy!
  private var mockRouter: LoginRouterMock!
  private var viewModel: LoginViewModel!
  // swiftlint:enable implicitly_unwrapped_optional
  private let mockVersionEnforcement = VersionEnforcement.Mock.forced

  private func lockedState(maxAttempts: Int, delay: TimeInterval) async {
    mockGetLockedWalletTimeLeftUseCase.callAsFunctionReturnValue = nil
    Container.shared.attemptsLimit.register { maxAttempts }
    viewModel = LoginViewModel(mode: .login(mockRouter))
    #expect(!mockLockWalletUseCase.callAsFunctionCalled)
    #expect(!mockUnlockWalletUseCase.callAsFunctionCalled)

    for i in 1...maxAttempts {
      mockRegisterLoginAttemptUseCase.callAsFunctionKindReturnValue = i
      if i == maxAttempts {
        let timeInterval = delay
        mockGetLockedWalletTimeLeftUseCase.callAsFunctionReturnValue = timeInterval
        Task { @MainActor in
          let duration = UInt64(timeInterval * 1_000_000_000)
          try? await Task.sleep(nanoseconds: duration)
          mockGetLockedWalletTimeLeftUseCase.callAsFunctionReturnValue = 0
        }
      }
      await attemptWithFailure(viewModel: viewModel)
      #expect(viewModel.attempts == i)
    }
  }

  private func biometricLockedState(maxAttempts: Int, delay: TimeInterval) async {
    mockGetLockedWalletTimeLeftUseCase.callAsFunctionReturnValue = nil
    Container.shared.attemptsLimit.register { maxAttempts }
    viewModel = LoginViewModel(mode: .login(mockRouter))
    #expect(!mockLockWalletUseCase.callAsFunctionCalled)
    #expect(!mockUnlockWalletUseCase.callAsFunctionCalled)

    for i in 1...maxAttempts {
      mockRegisterLoginAttemptUseCase.callAsFunctionKindReturnValue = i
      if i == maxAttempts {
        let timeInterval = delay
        mockGetLockedWalletTimeLeftUseCase.callAsFunctionReturnValue = timeInterval
        Task { @MainActor in
          let duration = UInt64(timeInterval * 1_000_000_000)
          try? await Task.sleep(nanoseconds: duration)
          mockGetLockedWalletTimeLeftUseCase.callAsFunctionReturnValue = 0
        }
      }
      await biometricAttemptFailure(viewModel: viewModel)
      #expect(viewModel.biometricAttempts == i)
    }
  }

  private func biometricAttemptFailure(viewModel: LoginViewModel) async {
    mockLoginBiometricUseCase.callAsFunctionThrowableError = TestingError.error

    await viewModel.promptBiometricAuthentication()

    #expect(viewModel.isBiometricAuthenticationAvailable)

    #expect(mockGetBiometricStateUseCase.callAsFunctionCalled)
    #expect(mockIsBiometricInvalidatedUseCase.callAsFunctionCalled)
    #expect(!mockLoginPinCodeUseCase.callAsFunctionFromCalled)
    #expect(mockLoginBiometricUseCase.callAsFunctionCalled)
  }

  private func attemptWithFailure(viewModel: LoginViewModel) async {
    mockLoginPinCodeUseCase.callAsFunctionFromThrowableError = TestingError.error

    viewModel.pinCode = inputPinCode

    viewModel.pinCodeAuthentication()

    try? await Task.sleep(nanoseconds: 100_000_000)

    #expect(viewModel.pinCode.isEmpty)
    #expect(!mockRouter.closeCalled)
    #expect(!viewModel.isBiometricAuthenticationAvailable)

    #expect(mockGetBiometricStateUseCase.callAsFunctionCalled)
    #expect(!mockIsBiometricInvalidatedUseCase.callAsFunctionCalled)
    #expect(mockLoginPinCodeUseCase.callAsFunctionFromCalled)
    #expect(!mockLoginBiometricUseCase.callAsFunctionCalled)
    #expect(mockGetBiometricStateUseCase.callAsFunctionCallsCount == 1)
    #expect(!mockFetchVersionEnforcementUseCase.callAsFunctionCalled)
  }

  private func assertAnalyticsEvent(index: Int = 0, matches predicate: (LoginViewModel.AnalyticsErrorEvent) -> Bool) {
    guard
      let event = mockAnalytics.logErrorEventReceivedInvocations[index] as? LoginViewModel.AnalyticsErrorEvent
    else {
      Issue.record("No analytics event")
      return
    }

    #expect(predicate(event))
    #expect(event.error() as? TestingError == .error)
  }
}
