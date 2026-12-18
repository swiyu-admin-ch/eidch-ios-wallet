import BITAnalytics
import BITCore
import BITL10n
import FactoryKit
import Foundation
import SwiftUI

// MARK: - ConfirmNewPinCodeViewModel

@MainActor
@Observable
final class ConfirmNewPinCodeViewModel: ViewModel, Vibrating {

  // MARK: Lifecycle

  init(router: ChangePinCodeInternalRoutes) {
    self.router = router
    originPinCode = router.context.newPinCode ?? ""
    super.init()
  }

  // MARK: Internal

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
      guard let uniquePassphrase = router.context.uniquePassphrase else { throw AuthError.missingUniquePassphrase }
      try updatePinCode(with: trimmedPinCode, and: uniquePassphrase)
      reset()
      closeFlow()
    } catch {
      attempts += 1
      vibrate()
      handleError(error)
    }
  }

  // MARK: Private

  private let originPinCode: String

  private let router: ChangePinCodeInternalRoutes

  @ObservationIgnored @Injected(\.attemptsLimitChangePinCode) private var attemptsLimit: Int
  @ObservationIgnored @Injected(\.pinCodeMinimumSize) private var pinCodeMinimumSize: Int

  @ObservationIgnored @Injected(\.updatePinCodeUseCase) private var updatePinCode: UpdatePinCodeUseCaseProtocol
  @ObservationIgnored @Injected(\.validatePinCodeRuleUseCase) private var validatePinCode: ValidatePinCodeRuleUseCaseProtocol

  private var attemptsLeft: Int {
    attemptsLimit - attempts
  }

  private func validatePinCodeRuleCompliance(_ pinCode: String) throws {
    try validatePinCode(pinCode)
    guard pinCode == originPinCode else { throw PinCodeError.mismatch }
  }

  private func closeFlow() {
    router.context.changePinCodeDelegate?.didChangePinCode()
    // back to settings
    router.pop(count: 3)
  }

  private func reset() {
    pinCode = ""
    attempts = 0
    errorMessage = nil
  }

  private func handleError(_ error: Error) {
    var displayCode = error is PinCodeError ? "" : log(error).displayCode
    if attemptsLeft <= 0 {
      router.context.newPinCodeDelegate?.didFail(displayCode: displayCode)
      router.pop()
      return
    }

    displayCode = displayCode.isEmpty ? "" : " (\(displayCode))"
    withAnimation {
      errorMessage = L10n.tkGlobalPasswordInputErrorIncorrect(attemptsLeft, displayCode)
    }
  }

}
