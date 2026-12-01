import BITAppAuth
import BITL10n
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - PinCodeView

struct PinCodeView: View {

  // MARK: Internal

  var body: some View {
    NewPinCodeForm(
      pinCode: $viewModel.pinCode,
      placeholder: L10n.tkOnboardingPasswordInputPlaceholder,
      accessibilityLabel: L10n.tkOnboardingPasswordInputAlt,
      message: L10n.tkOnboardingPasswordInputSubtitle,
      errorMessage: viewModel.errorMessage,
      attempts: viewModel.attempts,
      isSubmitEnabled: viewModel.isSubmitEnabled,
      onSubmit: viewModel.submit)
      .navigationTitle(L10n.tkOnboardingPasswordTitle)
      .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
      .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case content = "pinCodeContent"
  }

  @InjectedObservable(\.pinCodeViewModel) private var viewModel: PinCodeViewModel
}

#Preview {
  PinCodeView()
}
