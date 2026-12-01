import BITAppAuth
import BITL10n
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - PinCodeConfirmationView

struct PinCodeConfirmationView: View {

  // MARK: Internal

  var body: some View {
    PinCodeForm(
      pinCode: $viewModel.pinCode,
      placeholder: L10n.tkOnboardingPasswordConfirmationInputPlaceholder,
      accessibilityLabel: L10n.tkOnboardingPasswordConfirmationInputAlt,
      message: L10n.tkOnboardingPasswordConfirmationInputNote,
      errorMessage: viewModel.errorMessage,
      attempts: viewModel.attempts,
      textContentType: .newPassword,
      isSubmitEnabled: viewModel.isSubmitEnabled,
      onSubmit: viewModel.submit)
      .navigationTitle(L10n.tkOnboardingPasswordConfirmationTitle)
      .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
      .navigate(to: $viewModel.destination)
      .backButton(returningTo: OnboardingCheckpoints.pinCodeInformation)
      .navigationReturnToCheckpoint(trigger: $viewModel.isAttemptsLimitReached, checkpoint: OnboardingCheckpoints.pinCodeInformation)
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case content = "pinCodeConfirmationContent"
  }

  @InjectedObservable(\.pinCodeConfirmationViewModel) private var viewModel: PinCodeConfirmationViewModel
}

#Preview {
  PinCodeConfirmationView()
}
