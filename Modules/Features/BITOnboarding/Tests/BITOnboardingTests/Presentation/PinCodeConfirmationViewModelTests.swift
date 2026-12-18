// swiftlint:disable implicitly_unwrapped_optional
import BITL10n
import FactoryKit
import FactoryTesting
import Foundation
import Spyable
import Testing
@testable import BITAppAuth
@testable import BITOnboarding

@MainActor
@Suite(.container)
struct PinCodeConfirmationViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    viewModel = PinCodeConfirmationViewModel()
    viewModel.pinCode = pinCode
  }

  // MARK: Internal

  @Test
  mutating func initialState() {
    viewModel = PinCodeConfirmationViewModel()

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.errorMessage == nil)
    #expect(viewModel.attempts == 0)
  }

  @Test
  mutating func submit_validPinCode_withDisabledBiometrics_navigatesToBiometrics() {
    viewModel.pinCode = pinCode

    viewModel.submit()

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.errorMessage == nil)
    #expect(viewModel.attempts == 0)

    #expect(viewModel.destination == .biometrics)

    #expect(validatePinCodeRuleUseCase.callAsFunctionCallsCount == 1)
    #expect(getBiometricStateUseCase.callAsFunctionCallsCount == 1)
  }

  @Test
  func submit_validPinCode_withEnabledBiometrics_navigatesToBiometrics() {
    getBiometricStateUseCase.callAsFunctionReturnValue = .enabled

    viewModel.submit()

    #expect(viewModel.destination == .biometrics)
  }

  @Test
  func submit_validPinCode_withDeclinedBiometrics_navigatesToSetup() {
    getBiometricStateUseCase.callAsFunctionReturnValue = .declined

    viewModel.submit()

    #expect(viewModel.destination == .setup)
  }

  @Test
  func submit_validPinCode_withNotEnrolledBiometrics_navigatesToSetup() {
    getBiometricStateUseCase.callAsFunctionReturnValue = .notEnrolled

    viewModel.submit()

    #expect(viewModel.destination == .setup)
  }

  @Test
  mutating func submit_pinCodeMismatch_showsError() {
    validatePinCodeRuleUseCase.callAsFunctionThrowableError = nil

    viewModel.pinCode = "111111"
    viewModel.submit()

    #expect(viewModel.pinCode == "111111")
    #expect(viewModel.attempts == 1)
    #expect(viewModel.errorMessage == L10n.tkGlobalPasswordInputErrorIncorrect(4, ""))

    #expect(viewModel.destination == nil)
    #expect(!viewModel.isAttemptsLimitReached)
  }

  @Test
  mutating func submit_invalidPinCode_thenValidPinCode_recovers() {
    validatePinCodeRuleUseCase.callAsFunctionThrowableError = PinCodeError.tooShort

    viewModel.pinCode = "111"

    viewModel.submit()

    #expect(viewModel.attempts == 1)
    #expect(viewModel.errorMessage != nil)

    validatePinCodeRuleUseCase.callAsFunctionThrowableError = nil
    viewModel.pinCode = pinCode

    viewModel.submit()

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.attempts == 0)
    #expect(viewModel.errorMessage == nil)

    #expect(viewModel.destination == .biometrics)
  }

  @Test
  mutating func submit_tooManyAttempts_returnsToPinCodeInformationAndCallsDelegate() {
    Container.shared.attemptsLimit.register { 2 }

    viewModel = PinCodeConfirmationViewModel()

    validatePinCodeRuleUseCase.callAsFunctionThrowableError = PinCodeError.empty

    viewModel.submit()
    viewModel.submit()

    #expect(viewModel.attempts == 2)

    #expect(viewModel.isAttemptsLimitReached)
    #expect(spyDelegate.didTryTooManyAttemptsDisplayCodeReceivedDisplayCode == "")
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

  private var viewModel: PinCodeConfirmationViewModel!
  private var context: OnboardingContext!
  private var spyDelegate: PinCodeDelegateSpy!
  private var validatePinCodeRuleUseCase: ValidatePinCodeRuleUseCaseProtocolSpy!
  private var getBiometricStateUseCase: GetBiometricStateUseCaseProtocolSpy!

  private mutating func registerMocks() {
    let context = OnboardingContext()
    context.pincode = pinCode

    let spyDelegate = PinCodeDelegateSpy()
    context.pinCodeDelegate = spyDelegate

    Container.shared.onboardingContext.register { context }

    let validatePinCodeRuleUseCase = ValidatePinCodeRuleUseCaseProtocolSpy()

    let getBiometricStateUseCase = GetBiometricStateUseCaseProtocolSpy()
    getBiometricStateUseCase.callAsFunctionReturnValue = .disabled

    Container.shared.validatePinCodeRuleUseCase.register { validatePinCodeRuleUseCase }
    Container.shared.pinCodeMinimumSize.register { 6 }
    Container.shared.getBiometricStateUseCase.register { getBiometricStateUseCase }

    self.context = context
    self.spyDelegate = spyDelegate
    self.validatePinCodeRuleUseCase = validatePinCodeRuleUseCase
    self.getBiometricStateUseCase = getBiometricStateUseCase
  }
}
