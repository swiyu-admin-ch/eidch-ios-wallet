// swiftlint:disable implicitly_unwrapped_optional
import FactoryKit
import FactoryTesting
import Foundation
import Spyable
import Testing
@testable import BITAppAuth
@testable import BITL10n
@testable import BITOnboarding

// MARK: - PinCodeViewModelTests

@MainActor
@Suite(.container)
struct PinCodeViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    viewModel = PinCodeViewModel()
  }

  // MARK: Internal

  @Test
  func initialState() {
    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.attempts == 0)
    #expect(viewModel.errorMessage == nil)
  }

  @Test
  func isSubmitEnabled_emptyPinCode_false() {
    #expect(!viewModel.isSubmitEnabled)
  }

  @Test
  func isSubmitEnabled_validPinCode_true() {
    viewModel.pinCode = pinCode

    #expect(viewModel.isSubmitEnabled)
  }

  @Test
  mutating func submit_validPinCode_navigatesToConfirmation() {
    viewModel.pinCode = pinCode

    viewModel.submit()

    #expect(viewModel.destination == .pinCodeConfirmation)
    #expect(context.pincode == pinCode)

    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.attempts == 0)

    #expect(validatePinCodeRuleUseCase.callAsFunctionCallsCount == 1)
  }

  @Test
  mutating func submit_pinCodeTooShort_showsError() {
    validatePinCodeRuleUseCase.callAsFunctionThrowableError = PinCodeError.tooShort

    viewModel.pinCode = "123"

    viewModel.submit()

    #expect(viewModel.pinCode == "123")
    #expect(viewModel.attempts == 1)

    #expect(viewModel.errorMessage == PinCodeError.tooShort.localizedDescription)

    #expect(viewModel.destination == nil)
  }

  @Test
  mutating func submit_pinCodeTooLong_showsError() {
    validatePinCodeRuleUseCase.callAsFunctionThrowableError = PinCodeError.tooLong

    viewModel.pinCode = String(repeating: "1", count: 2049)

    viewModel.submit()

    #expect(viewModel.attempts == 1)
    #expect(viewModel.errorMessage == L10n.tkGlobalPasswordInputErrorTooLong(2048))
    #expect(viewModel.destination == nil)
  }

  @Test
  mutating func submit_pinCodeEmpty_showsError() {
    validatePinCodeRuleUseCase.callAsFunctionThrowableError = PinCodeError.empty

    viewModel.submit()

    #expect(viewModel.attempts == 1)

    #expect(viewModel.errorMessage == PinCodeError.empty.localizedDescription)

    #expect(viewModel.destination == nil)
  }

  // MARK: Private

  private let pinCode = "123456"

  private var viewModel: PinCodeViewModel!
  private var context: OnboardingContext!
  private var validatePinCodeRuleUseCase: ValidatePinCodeRuleUseCaseProtocolSpy!

  private mutating func registerMocks() {
    let context = OnboardingContext()
    Container.shared.onboardingContext.register { context }

    let validatePinCodeRuleUseCase =
      ValidatePinCodeRuleUseCaseProtocolSpy()

    Container.shared.validatePinCodeRuleUseCase.register {
      validatePinCodeRuleUseCase
    }

    self.context = context
    self.validatePinCodeRuleUseCase = validatePinCodeRuleUseCase
  }
}
