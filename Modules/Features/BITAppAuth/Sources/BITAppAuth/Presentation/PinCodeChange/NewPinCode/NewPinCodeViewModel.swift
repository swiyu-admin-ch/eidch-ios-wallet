import BITCore
import BITL10n
import BITTheming
import FactoryKit
import SwiftUI

// MARK: - NewPinCodeViewModel

@MainActor
@Observable
final class NewPinCodeViewModel: ViewModel {

  // MARK: Lifecycle

  init(router: ChangePinCodeInternalRoutes) {
    self.router = router
    super.init()
    self.router.context.newPinCodeDelegate = self
  }

  // MARK: Internal

  var toast: Toast?
  var pinCode = ""
  var errorMessage: String?

  var isSubmitEnabled: Bool {
    trimmedPinCode.count >= pinCodeMinimumSize
  }

  func submit() {
    guard isSubmitEnabled else { return }
    do {
      try validatePinCodeRule(trimmedPinCode)
    } catch {
      return handleError(error)
    }

    errorMessage = nil
    router.context.newPinCode = pinCode
    router.confirmNewPinCode()
  }

  // MARK: Private

  private let router: ChangePinCodeInternalRoutes

  @ObservationIgnored @Injected(\.pinCodeMinimumSize) private var pinCodeMinimumSize: Int
  @ObservationIgnored @Injected(\.pinCodeMaximumSize) private var pinCodeMaximumSize: Int
  @ObservationIgnored @Injected(\.validatePinCodeRuleUseCase) private var validatePinCodeRule: ValidatePinCodeRuleUseCaseProtocol

  private var trimmedPinCode: String {
    pinCode.trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private func handleError(_ error: Error) {
    withAnimation {
      errorMessage = switch error {
      case PinCodeError.tooLong:
        L10n.tkGlobalPasswordInputErrorTooLong(pinCodeMaximumSize)
      case is PinCodeError:
        error.localizedDescription
      default:
        "\(error.localizedDescription) (\(log(error).displayCode))"
      }
    }
  }
}

// MARK: NewPinCodeDelegate

extension NewPinCodeViewModel: NewPinCodeDelegate {
  func didFail(displayCode: String) {
    let codeSuffix = displayCode.isEmpty ? "" : " (\(displayCode))"
    toast = Toast(L10n.tkGlobalPasswordInputErrorTooManyAttempts(codeSuffix))
  }
}
