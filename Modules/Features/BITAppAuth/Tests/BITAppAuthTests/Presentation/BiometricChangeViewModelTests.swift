// swiftlint:disable implicitly_unwrapped_optional
import BITL10n
import FactoryKit
import Foundation
import Testing
@testable import BITAnalytics
@testable import BITAppAuth
@testable import BITCore
@testable import BITTestingCore

@MainActor
@Suite(.container)
struct BiometricChangeViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    createSuccessState()
    viewModel = BiometricChangeViewModel(router: router)
    viewModel.pinCode = Self.pinCode
  }

  // MARK: Internal

  @Test
  mutating func initialState_biometricsEnabled() {
    viewModel = BiometricChangeViewModel(router: router)

    #expect(viewModel.state == .password)
    #expect(viewModel.inputFieldMessage == nil)
    #expect(viewModel.attempts == 0)
    #expect(viewModel.inputFieldState == .normal)
    #expect(viewModel.biometricType == .faceID)
    #expect(viewModel.pinCode.isEmpty)
    #expect(!viewModel.isSubmitEnabled)
  }

  @Test
  mutating func initialState_biometricsNotEnrolled() {
    getBiometricStateUseCase.callAsFunctionReturnValue = .notEnrolled

    viewModel = BiometricChangeViewModel(router: router)

    #expect(viewModel.state == .disabledBiometrics)
    #expect(viewModel.inputFieldMessage == nil)
    #expect(viewModel.attempts == 0)
    #expect(viewModel.inputFieldState == .normal)
    #expect(viewModel.biometricType == .faceID)
    #expect(viewModel.pinCode.isEmpty)
  }

  @Test
  mutating func initialState_attemptsGreaterThanZero() {
    getLoginAttemptCounterUseCase.callAsFunctionKindReturnValue = 3

    viewModel = BiometricChangeViewModel(router: router)

    #expect(viewModel.attempts == 3)
    #expect(viewModel.inputFieldState == .normal)
    #expect(viewModel.inputFieldMessage == L10n.tkGlobalPasswordInputErrorIncorrect(2, ""))
  }

  @Test
  mutating func initialState_getAttemptsThrows_logsError() {
    getLoginAttemptCounterUseCase.callAsFunctionKindThrowableError = TestingError.error

    viewModel = BiometricChangeViewModel(router: router)

    #expect(analytics.logErrorEventCallsCount == 1)

    assertAnalyticsEvent {
      if case .couldNotGetLoginAttemptCounter = $0 { true } else { false }
    }
  }

  @Test
  mutating func pinCode_userTypesAfterError_resetsErrorState() async {
    getUniquePassphraseUseCase.callAsFunctionFromThrowableError = TestingError.error
    await viewModel.submit()
    #expect(viewModel.inputFieldState == .error)

    viewModel.pinCode = Self.pinCode

    #expect(viewModel.inputFieldState == .normal)
  }

  @Test(arguments: ["", "12345", " 12345", " 12345 ", "123 4"])
  mutating func isSubmitEnabled_invalidPin_returnsFalse(pinCode: String) {
    viewModel.pinCode = pinCode

    #expect(!viewModel.isSubmitEnabled)
  }

  @Test(arguments: ["123456", " 123456", " 123456 ", "123 45"])
  mutating func isSubmitEnabled_validPin_returnsTrue(pinCode: String) {
    viewModel.pinCode = pinCode

    #expect(viewModel.isSubmitEnabled)
  }

  @Test
  mutating func submit_success_changesBiometricStatusAndNavigates() async {
    await viewModel.submit()

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.inputFieldMessage == nil)
    #expect(viewModel.attempts == 0)
    #expect(viewModel.inputFieldState == .normal)

    #expect(getUniquePassphraseUseCase.callAsFunctionFromCallsCount == 1)
    #expect(getUniquePassphraseUseCase.callAsFunctionFromReceivedPinCode == Self.pinCode)

    #expect(changeBiometricStatusUseCase.callAsFunctionWithCallsCount == 1)
    #expect(changeBiometricStatusUseCase.callAsFunctionWithReceivedUniquePassphrase == uniquePassphrase)

    #expect(resetLoginAttemptCounterUseCase.callAsFunctionCallsCount == 1)

    #expect(router.popCalled)
  }

  @Test
  mutating func submit_getUniquePassphraseThrows_showsAndLogsError() async throws {
    viewModel.pinCode = Self.pinCode
    getUniquePassphraseUseCase.callAsFunctionFromThrowableError = TestingError.error

    await viewModel.submit()

    #expect(viewModel.pinCode == Self.pinCode)
    let event = try #require(analytics.logErrorEventReceivedErrorEvent as? AppErrorEvent)
    #expect(viewModel.inputFieldMessage == L10n.tkGlobalPasswordInputErrorIncorrect(3, " (\(event.displayCode))"))
    #expect(viewModel.attempts == registeredAttempts)
    #expect(viewModel.inputFieldState == .error)
    #expect(!router.popCalled)

    #expect(changeBiometricStatusUseCase.callAsFunctionWithCallsCount == 0)

    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedErrorEvent?.error() as? TestingError == .error)
  }

  @Test
  mutating func submit_getUniquePassphraseWrongPassphrase_showsError() async {
    viewModel.pinCode = Self.pinCode
    getUniquePassphraseUseCase.callAsFunctionFromThrowableError = UniquePassphraseRepositoryError.missingUniquePassphrase

    await viewModel.submit()

    #expect(viewModel.pinCode == Self.pinCode)
    #expect(viewModel.inputFieldMessage == L10n.tkGlobalPasswordInputErrorIncorrect(3, ""))
    #expect(viewModel.attempts == registeredAttempts)
    #expect(viewModel.inputFieldState == .error)
    #expect(!router.popCalled)

    #expect(changeBiometricStatusUseCase.callAsFunctionWithCallsCount == 0)

    #expect(!analytics.logErrorEventCalled)
  }

  @Test
  mutating func submit_changeBiometricStatusFailure_showsError() async throws {
    viewModel.pinCode = Self.pinCode
    changeBiometricStatusUseCase.callAsFunctionWithThrowableError = TestingError.error

    await viewModel.submit()

    #expect(viewModel.pinCode == Self.pinCode)
    let event = try #require(analytics.logErrorEventReceivedErrorEvent as? AppErrorEvent)
    #expect(viewModel.inputFieldMessage == L10n.tkGlobalPasswordInputErrorIncorrect(3, " (\(event.displayCode))"))
    #expect(viewModel.attempts == registeredAttempts)
    #expect(viewModel.inputFieldState == .error)
    #expect(!router.popCalled)

    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedErrorEvent?.error() as? TestingError == .error)
  }

  @Test
  mutating func submit_userCancel_resetsState() async {
    viewModel.pinCode = Self.pinCode
    changeBiometricStatusUseCase.callAsFunctionWithThrowableError = ChangeBiometricStatusError.userCancel

    await viewModel.submit()

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.inputFieldState == .normal)
    #expect(viewModel.inputFieldMessage == nil)
    #expect(viewModel.attempts == 0)
    #expect(!router.popCalled)

    #expect(registerLoginAttemptUseCase.callAsFunctionKindCallsCount == 0)
  }

  @Test
  mutating func submit_registerAttemptThrows_logsError() async {
    viewModel.pinCode = Self.pinCode
    getUniquePassphraseUseCase.callAsFunctionFromThrowableError = UniquePassphraseRepositoryError.missingUniquePassphrase
    registerLoginAttemptUseCase.callAsFunctionKindThrowableError = TestingError.error

    await viewModel.submit()

    #expect(viewModel.attempts == 1)
    #expect(!router.popCalled)
    #expect(!changeBiometricStatusUseCase.callAsFunctionWithCalled)

    #expect(analytics.logErrorEventCallsCount == 1)

    assertAnalyticsEvent {
      if case .couldNotRegisterLoginAttempt = $0 { true } else { false }
    }
  }

  @Test
  mutating func submit_resetCounterThrows_logsError() async {
    viewModel.pinCode = Self.pinCode
    resetLoginAttemptCounterUseCase.callAsFunctionThrowableError = TestingError.error

    await viewModel.submit()

    #expect(router.popCalled)
    #expect(analytics.logErrorEventCallsCount == 1)

    assertAnalyticsEvent {
      if case .couldNotResetLoginAttemptCounter = $0 { true } else { false }
    }
  }

  @Test
  mutating func submit_reachingAttemptsLimit_locksWallet() async {
    getUniquePassphraseUseCase.callAsFunctionFromThrowableError = PinCodeError.wrongPinCode
    Container.shared.attemptsLimit.register { 1 }
    viewModel = BiometricChangeViewModel(router: router)
    let notifications = NotificationCenter.default.notifications(named: .logout)
    viewModel.pinCode = Self.pinCode

    await viewModel.submit()

    let iterator = notifications.makeAsyncIterator()
    _ = await iterator.next()

    #expect(viewModel.attempts == registeredAttempts)
    #expect(viewModel.inputFieldState == .error)

    #expect(!router.popCalled)
    #expect(lockWalletUseCase.callAsFunctionCallsCount == 1)
  }

  @Test
  mutating func submit_reachingAttemptsLimitAndLockThrows_logsAndLogouts() async {
    getUniquePassphraseUseCase.callAsFunctionFromThrowableError = UniquePassphraseRepositoryError.missingUniquePassphrase
    lockWalletUseCase.callAsFunctionThrowableError = TestingError.error
    Container.shared.attemptsLimit.register { 1 }
    viewModel = BiometricChangeViewModel(router: router)

    let notifications = NotificationCenter.default.notifications(named: .logout)

    viewModel.pinCode = Self.pinCode
    await viewModel.submit()

    let iterator = notifications.makeAsyncIterator()
    _ = await iterator.next()

    #expect(!router.popCalled)
    #expect(analytics.logErrorEventCallsCount == 1)

    assertAnalyticsEvent {
      if case .couldNotLockWallet = $0 { true } else { false }
    }
  }

  @Test
  mutating func onAppear_withAttempts_resetsInputFieldState() {
    viewModel.attempts = 1
    viewModel.inputFieldState = .error

    viewModel.onAppear()

    #expect(viewModel.inputFieldMessage == nil)
    #expect(viewModel.attempts == 0)
    #expect(viewModel.inputFieldState == .normal)
  }

  // MARK: Private

  private static let pinCode = "123456"

  private let uniquePassphrase = Data(pinCode.utf8)
  private let registeredAttempts = 2

  private var router: BiometricChangeRouterRoutesMock!
  private var getUniquePassphraseUseCase: GetUniquePassphraseUseCaseProtocolSpy!
  private var changeBiometricStatusUseCase: ChangeBiometricStatusUseCaseProtocolSpy!
  private var getBiometricStateUseCase: GetBiometricStateUseCaseProtocolSpy!
  private var getLoginAttemptCounterUseCase: GetLoginAttemptCounterUseCaseProtocolSpy!
  private var resetLoginAttemptCounterUseCase: ResetLoginAttemptCounterUseCaseProtocolSpy!
  private var registerLoginAttemptUseCase: RegisterLoginAttemptUseCaseProtocolSpy!
  private var lockWalletUseCase: LockWalletUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!

  private var viewModel: BiometricChangeViewModel!

  private mutating func registerMocks() {
    let router = BiometricChangeRouterRoutesMock()

    let getUniquePassphraseUseCase = GetUniquePassphraseUseCaseProtocolSpy()
    let changeBiometricStatusUseCase = ChangeBiometricStatusUseCaseProtocolSpy()
    let getBiometricStateUseCase = GetBiometricStateUseCaseProtocolSpy()
    let getLoginAttemptCounterUseCase = GetLoginAttemptCounterUseCaseProtocolSpy()
    let resetLoginAttemptCounterUseCase = ResetLoginAttemptCounterUseCaseProtocolSpy()
    let registerLoginAttemptUseCase = RegisterLoginAttemptUseCaseProtocolSpy()
    let lockWalletUseCase = LockWalletUseCaseProtocolSpy()
    let analytics = AnalyticsProtocolSpy()

    getBiometricStateUseCase.callAsFunctionReturnValue = .enabled
    getLoginAttemptCounterUseCase.callAsFunctionKindReturnValue = 0

    Container.shared.getUniquePassphraseUseCase.register { getUniquePassphraseUseCase }
    Container.shared.changeBiometricStatusUseCase.register { changeBiometricStatusUseCase }
    Container.shared.getBiometricStateUseCase.register { getBiometricStateUseCase }
    Container.shared.getLoginAttemptCounterUseCase.register { getLoginAttemptCounterUseCase }
    Container.shared.resetLoginAttemptCounterUseCase.register { resetLoginAttemptCounterUseCase }
    Container.shared.registerLoginAttemptUseCase.register { registerLoginAttemptUseCase }
    Container.shared.lockWalletUseCase.register { lockWalletUseCase }
    Container.shared.analytics.register { analytics }
    Container.shared.pinCodeMinimumSize.register { 6 }

    self.router = router
    self.getUniquePassphraseUseCase = getUniquePassphraseUseCase
    self.changeBiometricStatusUseCase = changeBiometricStatusUseCase
    self.getBiometricStateUseCase = getBiometricStateUseCase
    self.getLoginAttemptCounterUseCase = getLoginAttemptCounterUseCase
    self.resetLoginAttemptCounterUseCase = resetLoginAttemptCounterUseCase
    self.registerLoginAttemptUseCase = registerLoginAttemptUseCase
    self.lockWalletUseCase = lockWalletUseCase
    self.analytics = analytics
  }

  private func createSuccessState() {
    getUniquePassphraseUseCase.callAsFunctionFromReturnValue = uniquePassphrase
    registerLoginAttemptUseCase.callAsFunctionKindReturnValue = registeredAttempts
  }

  private func assertAnalyticsEvent(index: Int = 0, matches predicate: (BiometricChangeViewModel.AnalyticsErrorEvent) -> Bool) {
    guard
      let event = analytics.logErrorEventReceivedInvocations[index] as? BiometricChangeViewModel.AnalyticsErrorEvent
    else {
      Issue.record("No analytics event")
      return
    }

    #expect(predicate(event))
    #expect(event.error() as? TestingError == .error)
  }
}
