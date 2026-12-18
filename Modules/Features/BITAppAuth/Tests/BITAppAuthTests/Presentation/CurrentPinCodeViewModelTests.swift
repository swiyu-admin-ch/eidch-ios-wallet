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
struct CurrentPinCodeViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    createSuccessState()
    viewModel = CurrentPinCodeViewModel(router: router)
  }

  // MARK: Internal

  @Test
  func initialState() {
    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.errorMessage == nil)
    #expect(viewModel.attempts == 0)
    #expect(!viewModel.isSubmitEnabled)
    #expect(router.context.uniquePassphrase == nil)
    #expect(router.context.newPinCode == nil)
  }

  @Test
  mutating func initialState_whenAttemptsAreGreaterThanZero() {
    getLoginAttemptCounterUseCase.callAsFunctionKindReturnValue = 4

    viewModel = CurrentPinCodeViewModel(router: router)

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.errorMessage == L10n.tkGlobalPasswordInputErrorIncorrect(1, ""))
    #expect(viewModel.attempts == 4)
  }

  @Test
  mutating func initialState_gettingAttemptsThrows_logsError() {
    getLoginAttemptCounterUseCase.callAsFunctionKindThrowableError = TestingError.error

    viewModel = CurrentPinCodeViewModel(router: router)

    #expect(analytics.logErrorEventCallsCount == 1)
    guard
      case .couldNotGetLoginAttemptCounter(let error) = analytics.logErrorEventReceivedErrorEvent as? CurrentPinCodeViewModel.AnalyticsErrorEvent,
      error as? TestingError == TestingError.error
    else {
      Issue.record("Wrong error event")
      return
    }

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.errorMessage == nil)
    #expect(viewModel.attempts == 0)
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
  mutating func submit_success_navigatesToNewPinCode() {
    viewModel.pinCode = Self.pinCode

    viewModel.submit()

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.errorMessage == nil)
    #expect(viewModel.attempts == 0)

    #expect(router.context.uniquePassphrase == uniquePassphrase)
    #expect(router.context.newPinCode == nil)
    #expect(router.newPinCodeCalled)

    #expect(getUniquePassphraseUseCase.callAsFunctionFromCallsCount == 1)
    #expect(getUniquePassphraseUseCase.callAsFunctionFromReceivedPinCode == Self.pinCode)
    #expect(resetLoginAttemptCounterUseCase.callAsFunctionCallsCount == 1)
  }

  @Test
  mutating func submit_wrongPinCode_showsRemaining() {
    registerLoginAttemptUseCase.callAsFunctionKindReturnValue = 1
    getUniquePassphraseUseCase.callAsFunctionFromThrowableError = UniquePassphraseRepositoryError.missingUniquePassphrase
    viewModel.pinCode = Self.pinCode

    viewModel.submit()

    #expect(viewModel.errorMessage == L10n.tkGlobalPasswordInputErrorIncorrect(4, ""))
    #expect(viewModel.attempts == 1)
    #expect(!analytics.logErrorEventCalled)
  }

  @Test
  mutating func submit_wrongPinCode_showsError() throws {
    viewModel.pinCode = Self.pinCode
    getUniquePassphraseUseCase.callAsFunctionFromThrowableError = PinCodeError.wrongPinCode

    viewModel.submit()

    #expect(viewModel.pinCode == Self.pinCode)
    let event = try #require(analytics.logErrorEventReceivedErrorEvent as? AppErrorEvent)
    #expect(viewModel.errorMessage == L10n.tkGlobalPasswordInputErrorIncorrect(3, " (\(event.displayCode))"))
    #expect(viewModel.attempts == registeredAttempts)

    #expect(router.context.uniquePassphrase == nil)
    #expect(router.context.newPinCode == nil)
    #expect(!router.newPinCodeCalled)

    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedErrorEvent?.error() as? PinCodeError == .wrongPinCode)
  }

  @Test
  mutating func submit_registerAttemptThrows_logsAndShowsError() {
    viewModel.pinCode = Self.pinCode
    getUniquePassphraseUseCase.callAsFunctionFromThrowableError = PinCodeError.wrongPinCode
    registerLoginAttemptUseCase.callAsFunctionKindThrowableError = TestingError.error

    viewModel.submit()

    #expect(router.context.uniquePassphrase == nil)
    #expect(!router.newPinCodeCalled)
    #expect(viewModel.attempts == 1)

    #expect(analytics.logErrorEventCallsCount == 2)
    #expect(analytics.logErrorEventReceivedInvocations[0].error() as? PinCodeError == .wrongPinCode)
    guard
      case .couldNotRegisterLoginAttempt(let error) = analytics.logErrorEventReceivedInvocations[1] as? CurrentPinCodeViewModel.AnalyticsErrorEvent,
      error as? TestingError == TestingError.error
    else {
      Issue.record("Wrong error event")
      return
    }
  }

  @Test
  mutating func submit_resetCounterThrows_navigatesAndLogsError() {
    viewModel.pinCode = Self.pinCode
    resetLoginAttemptCounterUseCase.callAsFunctionThrowableError = TestingError.error

    viewModel.submit()

    #expect(router.context.uniquePassphrase == uniquePassphrase)
    #expect(router.newPinCodeCalled)

    #expect(analytics.logErrorEventCallsCount == 1)
    guard
      case .couldNotResetLoginAttemptCounter(let error) = analytics.logErrorEventReceivedErrorEvent as? CurrentPinCodeViewModel.AnalyticsErrorEvent,
      error as? TestingError == TestingError.error
    else {
      Issue.record("Wrong error event")
      return
    }
  }

  @Test
  mutating func submit_reachingAttemptsLimit_locksWallet() async {
    getUniquePassphraseUseCase.callAsFunctionFromThrowableError = PinCodeError.wrongPinCode
    Container.shared.attemptsLimit.register { 1 }
    viewModel = CurrentPinCodeViewModel(router: router)

    let expectation = NotificationCenter.default.notifications(named: .logout)

    viewModel.submit()

    let iterator = expectation.makeAsyncIterator()
    _ = await iterator.next()

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.attempts == registeredAttempts)

    #expect(router.context.uniquePassphrase == nil)
    #expect(router.context.newPinCode == nil)
    #expect(!router.newPinCodeCalled)
    #expect(lockWalletUseCase.callAsFunctionCallsCount == 1)
  }

  @Test
  mutating func submit_reachingAttemptsLimitAndLockThrows_logsAndLogouts() async {
    getUniquePassphraseUseCase.callAsFunctionFromThrowableError = PinCodeError.wrongPinCode
    lockWalletUseCase.callAsFunctionThrowableError = TestingError.error
    Container.shared.attemptsLimit.register { 1 }
    viewModel = CurrentPinCodeViewModel(router: router)

    let expectation = NotificationCenter.default.notifications(named: .logout)

    viewModel.submit()

    let iterator = expectation.makeAsyncIterator()
    _ = await iterator.next()

    #expect(router.context.uniquePassphrase == nil)
    #expect(router.context.newPinCode == nil)
    #expect(!router.newPinCodeCalled)

    #expect(analytics.logErrorEventCallsCount == 2)
    #expect(analytics.logErrorEventReceivedInvocations[0].error() as? PinCodeError == .wrongPinCode)
    guard
      case .couldNotLockWallet(let error) = analytics.logErrorEventReceivedInvocations[1] as? CurrentPinCodeViewModel.AnalyticsErrorEvent,
      error as? TestingError == TestingError.error
    else {
      Issue.record("Wrong error event")
      return
    }
  }

  @Test
  mutating func onAppear_withAttempts_resetsErrorMessage() {
    viewModel.attempts = 1

    viewModel.onAppear()

    #expect(viewModel.errorMessage == nil)
    #expect(viewModel.attempts == 0)
  }

  // MARK: Private

  private static let pinCode = "123456"

  private let uniquePassphrase = Data(pinCode.utf8)
  private let registeredAttempts = 2

  private var router: ChangePinRouterMock!
  private var getUniquePassphraseUseCase: GetUniquePassphraseUseCaseProtocolSpy!
  private var getLoginAttemptCounterUseCase: GetLoginAttemptCounterUseCaseProtocolSpy!
  private var resetLoginAttemptCounterUseCase: ResetLoginAttemptCounterUseCaseProtocolSpy!
  private var registerLoginAttemptUseCase: RegisterLoginAttemptUseCaseProtocolSpy!
  private var lockWalletUseCase: LockWalletUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!

  private var viewModel: CurrentPinCodeViewModel!

  private mutating func registerMocks() {
    let router = ChangePinRouterMock()

    let getUniquePassphraseUseCase = GetUniquePassphraseUseCaseProtocolSpy()
    let getLoginAttemptCounterUseCase = GetLoginAttemptCounterUseCaseProtocolSpy()
    let resetLoginAttemptCounterUseCase = ResetLoginAttemptCounterUseCaseProtocolSpy()
    let registerLoginAttemptUseCase = RegisterLoginAttemptUseCaseProtocolSpy()
    let lockWalletUseCase = LockWalletUseCaseProtocolSpy()
    let analytics = AnalyticsProtocolSpy()

    getLoginAttemptCounterUseCase.callAsFunctionKindReturnValue = 0

    Container.shared.getUniquePassphraseUseCase.register { getUniquePassphraseUseCase }
    Container.shared.getLoginAttemptCounterUseCase.register { getLoginAttemptCounterUseCase }
    Container.shared.resetLoginAttemptCounterUseCase.register { resetLoginAttemptCounterUseCase }
    Container.shared.registerLoginAttemptUseCase.register { registerLoginAttemptUseCase }
    Container.shared.lockWalletUseCase.register { lockWalletUseCase }
    Container.shared.analytics.register { analytics }
    Container.shared.pinCodeMinimumSize.register { 6 }

    self.router = router
    self.getUniquePassphraseUseCase = getUniquePassphraseUseCase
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
}
