import BITL10n
import FactoryKit
import FactoryTesting
import Spyable
import Testing
@testable import BITOTP

@Suite(.container) @MainActor
struct OTPCodeViewModelTests {

  // MARK: Lifecycle

  init() {
    let verifyOTPUseCase = VerifyOTPUseCaseProtocolSpy()
    self.verifyOTPUseCase = verifyOTPUseCase
    let setOTPEnabledUseCase = SetOTPEnabledUseCaseProtocolSpy()
    self.setOTPEnabledUseCase = setOTPEnabledUseCase

    Container.shared.verifyOTPUseCase.register { verifyOTPUseCase }
    Container.shared.setOTPEnabledUseCase.register { setOTPEnabledUseCase }

    viewModel = OTPCodeViewModel(email: "user@example.admin.ch")
  }

  // MARK: Internal

  @Test
  func onCodeChange_sanitizesToSixDigits() {
    viewModel.onCodeChange("12a34-5678")

    #expect(viewModel.code == "123456")
  }

  @Test
  func onCodeChange_keepsOnlyDecimalDigitsFromPastedValue() {
    viewModel.onCodeChange("12Ⅻ٣a4½5")

    #expect(viewModel.code == "12345")
  }

  @Test
  func onCodeChange_withSixDigits_autoSubmits() async {
    viewModel.onCodeChange("123456")
    try? await Task.sleep(nanoseconds: 100_000_000)

    #expect(verifyOTPUseCase.callAsFunctionEmailCodeReceivedInvocations.count == 1)
    #expect(verifyOTPUseCase.callAsFunctionEmailCodeReceivedInvocations.first?.email == "user@example.admin.ch")
    #expect(verifyOTPUseCase.callAsFunctionEmailCodeReceivedInvocations.first?.code == "123456")
  }

  @Test
  func submit_success_navigatesToEIDRequest() async {
    viewModel.onCodeChange("123456")
    await viewModel.submit()

    switch viewModel.destination {
    case .external(.eidRequest):
      #expect(true)
    default:
      Issue.record("Expected navigation to eID request")
    }
    #expect(setOTPEnabledUseCase.callAsFunctionCallsCount == 1)
  }

  @Test
  func submit_whileSubmitting_doesNotTriggerVerification() async {
    viewModel.code = "123456"
    viewModel.isSubmitting = true

    await viewModel.submit()

    #expect(verifyOTPUseCase.callAsFunctionEmailCodeReceivedInvocations.isEmpty)
  }

  @Test
  func submit_invalidCode_showsInlineErrorAndDisablesSubmit() async {
    verifyOTPUseCase.callAsFunctionEmailCodeThrowableError = OTPError.invalidFormat

    viewModel.onCodeChange("123456")
    await viewModel.submit()

    #expect(viewModel.errorMessage == L10n.tkEidRequestOtpCodeErrorInvalid)
    #expect(!viewModel.isSubmissionAllowed)
  }

  @Test
  func submit_expiredOTP_setsToastAndDismissesToEmail() async {
    verifyOTPUseCase.callAsFunctionEmailCodeThrowableError = OTPError.otpExpired
    var toastMessage: String?
    let viewModel = OTPCodeViewModel(email: "user@example.admin.ch", onToastMessage: { toastMessage = $0 })

    viewModel.onCodeChange("123456")
    await viewModel.submit()

    #expect(toastMessage == L10n.tkEidRequestOtpCodeToastExpired)
    #expect(viewModel.isBackTriggered)
  }

  @Test
  func submit_tooManyRequests_navigatesToTooManyAttempts() async {
    verifyOTPUseCase.callAsFunctionEmailCodeThrowableError = OTPError.tooManyRequests

    viewModel.onCodeChange("123456")
    await viewModel.submit()

    switch viewModel.destination {
    case .error(.tooManyAttempts):
      #expect(true)
    default:
      Issue.record("Expected too many attempts screen")
    }
    #expect(!viewModel.isBackTriggered)
  }

  @Test
  func submit_serviceDeactivated_navigatesToUnavailable() async {
    verifyOTPUseCase.callAsFunctionEmailCodeThrowableError = OTPError.serviceDeactivated

    viewModel.onCodeChange("123456")
    await viewModel.submit()

    switch viewModel.destination {
    case .error(.unavailable):
      #expect(true)
    default:
      Issue.record("Expected unavailable screen")
    }
  }

  // MARK: Private

  private var viewModel: OTPCodeViewModel
  private let verifyOTPUseCase: VerifyOTPUseCaseProtocolSpy
  private let setOTPEnabledUseCase: SetOTPEnabledUseCaseProtocolSpy
}
