import BITAppAuth
import BITCore
import BITL10n
import BITTheming
import FactoryKit
import Spyable
import SwiftUI

// MARK: - PinCodeViewModel

@MainActor
@Observable
final class PinCodeViewModel: ViewModel, Vibrating {

  // MARK: Internal

  var attempts = 0 // Attempts are used by the ShakeEffect
  var pinCode = ""
  var destination: OnboardingDestinations?
  var errorMessage: String?

  var isSubmitEnabled: Bool {
    trimmedPinCode.count >= pinCodeMinimumSize
  }

  func submit() {
    do {
      try validatePinCodeRuleUseCase(trimmedPinCode)
      context.pincode = trimmedPinCode
      reset()
      destination = .pinCodeConfirmation
    } catch {
      attempts += 1
      vibrate()
      handleError(error)
    }
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.pinCodeMinimumSize) private var pinCodeMinimumSize: Int
  @ObservationIgnored @Injected(\.pinCodeMaximumSize) private var pinCodeMaximumSize: Int
  @ObservationIgnored @Injected(\.validatePinCodeRuleUseCase) private var validatePinCodeRuleUseCase
  @ObservationIgnored @Injected(\.onboardingContext) private var context

  private var trimmedPinCode: String {
    pinCode.trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private func reset() {
    pinCode = ""
    attempts = 0
    errorMessage = nil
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

// MARK: - PinCodeDelegate

@Spyable(behindPreprocessorFlag: "DEBUG")
@MainActor
public protocol PinCodeDelegate: AnyObject {
  func didTryTooManyAttempts(displayCode: String)
}
