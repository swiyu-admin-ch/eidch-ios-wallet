// swiftlint:disable implicitly_unwrapped_optional
import BITL10n
import FactoryKit
import Spyable
import Testing
@testable import BITAnalytics
@testable import BITAppAuth
@testable import BITCore
@testable import BITTestingCore

@MainActor
@Suite(.container)
struct ConfirmNewPinCodeViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    viewModel = ConfirmNewPinCodeViewModel(router: router)
  }

  // MARK: Internal

  @Test
  func initialState() {
    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.errorMessage == nil)
    #expect(viewModel.attempts == 0)
  }

  @Test
  mutating func submit_validPinCode_closesFlow() {
    viewModel.pinCode = pinCode

    viewModel.submit()

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.errorMessage == nil)
    #expect(viewModel.attempts == 0)
    #expect(router.popCountCalled)
    #expect(router.popCountCalledValue == 3)

    #expect(validatePinCodeRuleUseCase.callAsFunctionCallsCount == 1)
    #expect(updatePinCodeUseCase.callAsFunctionWithAndCallsCount == 1)
    #expect(updatePinCodeUseCase.callAsFunctionWithAndReceivedArguments?.newPinCode == pinCode)
    #expect(updatePinCodeUseCase.callAsFunctionWithAndReceivedArguments?.uniquePassphrase == router.context.uniquePassphrase)
    #expect(!analytics.logErrorEventCalled)
  }

  @Test
  mutating func submit_pinCodeMismatch_showsError() {
    validatePinCodeRuleUseCase.callAsFunctionThrowableError = nil

    viewModel.pinCode = "123456789"
    viewModel.submit()

    #expect(!viewModel.pinCode.isEmpty)
    #expect(viewModel.errorMessage == L10n.tkGlobalPasswordInputErrorIncorrect(2, ""))
    #expect(!router.popCountCalled)
    #expect(viewModel.attempts == 1)
    #expect(!updatePinCodeUseCase.callAsFunctionWithAndCalled)
    #expect(!analytics.logErrorEventCalled)
  }

  @Test
  mutating func submit_pinCodeTooShort_showsError() {
    validatePinCodeRuleUseCase.callAsFunctionThrowableError = PinCodeError.tooShort

    viewModel.pinCode = "123"
    viewModel.submit()

    #expect(!viewModel.pinCode.isEmpty)
    #expect(viewModel.errorMessage == L10n.tkGlobalPasswordInputErrorIncorrect(2, ""))
    #expect(!router.popCountCalled)
    #expect(viewModel.attempts == 1)
    #expect(!updatePinCodeUseCase.callAsFunctionWithAndCalled)
    #expect(!analytics.logErrorEventCalled)
  }

  @Test
  mutating func submit_pinCodeTooManyAttempts_closesFlowWithoutLogging() {
    Container.shared.attemptsLimitChangePinCode.register { 2 }
    viewModel = ConfirmNewPinCodeViewModel(router: router)

    validatePinCodeRuleUseCase.callAsFunctionThrowableError = PinCodeError.empty

    viewModel.submit()
    viewModel.submit()

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.errorMessage != nil)
    #expect(viewModel.attempts == 2)

    #expect(router.popCalled)
    #expect(!updatePinCodeUseCase.callAsFunctionWithAndCalled)
    #expect(!analytics.logErrorEventCalled)
  }

  @Test
  mutating func submit_missingUniquePassphrase_logsAndShowsError() throws {
    router.context.uniquePassphrase = nil
    viewModel.pinCode = pinCode

    viewModel.submit()

    #expect(!viewModel.pinCode.isEmpty)
    let event = try #require(analytics.logErrorEventReceivedErrorEvent as? AppErrorEvent)
    #expect(viewModel.errorMessage?.hasSuffix(" (\(event.displayCode))") == true)
    #expect(!router.popCountCalled)
    #expect(viewModel.attempts == 1)
    #expect(!updatePinCodeUseCase.callAsFunctionWithAndCalled)
    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedErrorEvent?.error() as? AuthError == .missingUniquePassphrase)
  }

  @Test(arguments: ["", "12345", " 12345", " 12345 ", "123 4"])
  func isSubmitEnabled_invalidPin_returnsFalse(pinCode: String) {
    viewModel.pinCode = pinCode

    #expect(!viewModel.isSubmitEnabled)
  }

  @Test(arguments: ["123456", " 123456", " 123456 ", "123 45"])
  func isSubmitEnabled_validPin_returnsTrue(pinCode: String) {
    viewModel.pinCode = pinCode

    #expect(viewModel.isSubmitEnabled)
  }

  // MARK: Private

  private let pinCode = "123456"

  private var viewModel: ConfirmNewPinCodeViewModel!
  private var router: ChangePinRouterMock!
  private var validatePinCodeRuleUseCase: ValidatePinCodeRuleUseCaseProtocolSpy!
  private var updatePinCodeUseCase: UpdatePinCodeUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!

  private mutating func registerMocks() {
    let router = ChangePinRouterMock()
    router.context.uniquePassphrase = pinCode.data(using: .utf8)
    router.context.newPinCode = pinCode

    let validatePinCodeRuleUseCase = ValidatePinCodeRuleUseCaseProtocolSpy()
    let updatePinCodeUseCase = UpdatePinCodeUseCaseProtocolSpy()
    let analytics = AnalyticsProtocolSpy()

    Container.shared.validatePinCodeRuleUseCase.register { validatePinCodeRuleUseCase }
    Container.shared.pinCodeMinimumSize.register { 6 }
    Container.shared.updatePinCodeUseCase.register { updatePinCodeUseCase }
    Container.shared.analytics.register { analytics }

    self.router = router
    self.validatePinCodeRuleUseCase = validatePinCodeRuleUseCase
    self.updatePinCodeUseCase = updatePinCodeUseCase
    self.analytics = analytics
  }
}
