import BITL10n
import FactoryKit
import FactoryTesting
import Spyable
import Testing
@testable import BITOTP

@Suite(.container) @MainActor
struct OTPEmailViewModelTests {

  // MARK: Lifecycle

  init() {
    let requestOTPUseCase = RequestOTPUseCaseProtocolSpy()
    self.requestOTPUseCase = requestOTPUseCase

    Container.shared.requestOTPUseCase.register { requestOTPUseCase }

    viewModel = OTPEmailViewModel()
  }

  // MARK: Internal

  @Test
  func init_defaultState_emptyEmailAndInvalidFormat() {
    #expect(viewModel.email == "")
    #expect(!viewModel.isEmailFormatValid)
    #expect(!viewModel.isSubmitEnabled)
  }

  @Test
  func onEmailChange_invalidFormatAfterDebounce_doesNotShowInlineError() async {
    viewModel.onEmailChange("invalid")
    try? await Task.sleep(nanoseconds: 350_000_000)

    #expect(!viewModel.isEmailFormatValid)
    #expect(viewModel.errorMessage == nil)
    #expect(!viewModel.isSubmitEnabled)
  }

  @Test
  func submit_invalidEmail_doesNotRequestOTP() async {
    viewModel.onEmailChange("invalid")
    await viewModel.submit()

    #expect(!requestOTPUseCase.callAsFunctionEmailCalled)
    #expect(viewModel.errorMessage == nil)
  }

  @Test
  func submit_success_navigatesToCodeScreen() async {
    viewModel.onEmailChange("User.Name@Example.Admin.CH")
    await viewModel.submit()

    #expect(requestOTPUseCase.callAsFunctionEmailReceivedInvocations == ["user.name@example.admin.ch"])

    switch viewModel.destination {
    case .code(let email, _):
      #expect(email == "user.name@example.admin.ch")
      #expect(true)
    default:
      Issue.record("Expected navigation to otp code")
    }
  }

  @Test
  func submit_forbiddenEmail_showsFieldError() async {
    requestOTPUseCase.callAsFunctionEmailThrowableError = OTPError.forbiddenEmail

    viewModel.onEmailChange("user@example.admin.ch")
    await viewModel.submit()

    #expect(viewModel.errorMessage == L10n.tkEidRequestOtpEmailErrorForbidden)
    #expect(viewModel.destination == nil)
    #expect(!viewModel.isSubmitEnabled)
  }

  @Test
  func submit_invalidFormatFromBackend_showsFieldError() async {
    requestOTPUseCase.callAsFunctionEmailThrowableError = OTPError.invalidFormat

    viewModel.onEmailChange("user@example.admin.ch")
    await viewModel.submit()

    #expect(viewModel.errorMessage == L10n.tkEidRequestOtpEmailErrorInvalidFormat)
    #expect(viewModel.destination == nil)
  }

  @Test
  func submit_serviceDeactivated_navigatesToUnavailable() async {
    requestOTPUseCase.callAsFunctionEmailThrowableError = OTPError.serviceDeactivated

    viewModel.onEmailChange("user@example.admin.ch")
    await viewModel.submit()

    switch viewModel.destination {
    case .error(.unavailable):
      #expect(true)
    default:
      Issue.record("Expected navigation to unavailable screen")
    }
  }

  @Test
  func submit_invalidClientAttestation_navigatesToRetryErrorScreen() async {
    requestOTPUseCase.callAsFunctionEmailThrowableError = OTPError.invalidClientAttestation

    viewModel.onEmailChange("user@example.admin.ch")
    await viewModel.submit()

    if case .error = viewModel.destination {
      #expect(true)
    } else {
      Issue.record("Expected navigation to retry error screen")
    }

    #expect(viewModel.errorMessage == nil)
  }

  @Test
  func submit_unknownError_navigatesToRetryErrorScreen() async {
    requestOTPUseCase.callAsFunctionEmailThrowableError = OTPError.unknown

    viewModel.onEmailChange("user@example.admin.ch")
    await viewModel.submit()

    if case .error = viewModel.destination {
      #expect(true)
    } else {
      Issue.record("Expected navigation to retry error screen")
    }

    #expect(viewModel.errorMessage == nil)
  }

  // MARK: Private

  private let viewModel: OTPEmailViewModel
  private let requestOTPUseCase: RequestOTPUseCaseProtocolSpy
}
