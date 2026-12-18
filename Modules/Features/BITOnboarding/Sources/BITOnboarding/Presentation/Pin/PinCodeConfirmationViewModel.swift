import BITAppAuth
import BITCore
import BITL10n
import FactoryKit
import Foundation
import SwiftUI

@MainActor
@Observable
public final class PinCodeConfirmationViewModel: ViewModel, Vibrating {

  // MARK: Lifecycle

  override init() {
    let context = Container.shared.onboardingContext()
    originPinCode = context.pincode ?? ""
    delegate = context.pinCodeDelegate
  }

  // MARK: Internal

  var destination: OnboardingDestinations?
  var isAttemptsLimitReached = false
  var attempts = 0
  var pinCode = ""
  var errorMessage: String?

  var isSubmitEnabled: Bool {
    pinCode.trimmingCharacters(in: .whitespacesAndNewlines).count >= pinCodeMinimumSize
  }

  func submit() {
    do {
      let trimmedPinCode = pinCode.trimmingCharacters(in: .whitespacesAndNewlines)
      try validatePinCodeRuleCompliance(trimmedPinCode)
      reset()
      nextOnboardingStep()
    } catch {
      attempts += 1
      vibrate()
      handleError(error)
    }
  }

  // MARK: Private

  private let originPinCode: String

  private weak var delegate: PinCodeDelegate?

  @ObservationIgnored @Injected(\.attemptsLimit) private var attemptsLimit: Int
  @ObservationIgnored @Injected(\.pinCodeMinimumSize) private var pinCodeMinimumSize: Int
  @ObservationIgnored @Injected(\.getBiometricStateUseCase) private var getBiometricStateUseCase
  @ObservationIgnored @Injected(\.validatePinCodeRuleUseCase) private var validatePinCodeRuleUseCase

  private var attemptsLeft: Int {
    attemptsLimit - attempts
  }

  private func validatePinCodeRuleCompliance(_ pinCode: String) throws {
    try validatePinCodeRuleUseCase(pinCode)
    guard pinCode == originPinCode else { throw PinCodeError.mismatch }
  }

  private func nextOnboardingStep() {
    switch getBiometricStateUseCase() {
    case .declined,
         .notEnrolled:
      destination = .setup

    case .disabled,
         .enabled:
      destination = .biometrics
    }
  }

  private func reset() {
    pinCode = ""
    attempts = 0
    errorMessage = nil
  }

  private func handleError(_ error: Error) {
    var displayCode = error is PinCodeError ? "" : log(error).displayCode
    if attemptsLeft <= 0 {
      delegate?.didTryTooManyAttempts(displayCode: displayCode)
      isAttemptsLimitReached = true
      return
    }

    displayCode = displayCode.isEmpty ? "" : " (\(displayCode))"
    withAnimation {
      errorMessage = L10n.tkGlobalPasswordInputErrorIncorrect(attemptsLeft, displayCode)
    }
  }
}
