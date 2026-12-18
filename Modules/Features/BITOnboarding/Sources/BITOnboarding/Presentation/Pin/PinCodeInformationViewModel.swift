import BITCore
import BITL10n
import BITTheming
import FactoryKit
import Foundation
import SwiftUI

// MARK: - PinCodeInformationViewModel

@MainActor
@Observable
class PinCodeInformationViewModel: ViewModel {

  // MARK: Internal

  var destination: OnboardingDestinations?

  var primaryText: String = L10n.tkOnboardingPasswordIntroductionPrimary
  var secondaryText: String = L10n.tkOnboardingPasswordIntroductionSecondary
  let image: Image = Assets.lock.swiftUIImage
  let backgroundImage: Image = ThemingAssets.Gradient.gradient8.swiftUIImage
  let buttonLabelText: String = L10n.tkOnboardingPasswordIntroductionButtonPrimary

  func nextOnboardingStep() {
    context.pinCodeDelegate = self
    destination = .pinCode
  }

  func onAppear() {
    if hasTooManyAttemptsBeingTried {
      hasTooManyAttemptsBeingTried = false
      return
    }
    resetTexts()
  }

  // MARK: Private

  private var hasTooManyAttemptsBeingTried = false

  @ObservationIgnored @Injected(\.onboardingContext) private var context

  private func resetTexts() {
    secondaryText = L10n.tkOnboardingPasswordIntroductionSecondary
  }

}

// MARK: PinCodeDelegate

extension PinCodeInformationViewModel: PinCodeDelegate {
  func didTryTooManyAttempts(displayCode: String) {
    let codeSuffix = displayCode.isEmpty ? "" : " (\(displayCode))"
    secondaryText = L10n.tkGlobalPasswordInputErrorTooManyAttempts(codeSuffix)
    hasTooManyAttemptsBeingTried = true
  }
}
