import BITL10n
import BITTheming
import FactoryKit
import SwiftUI

struct NewPinCodeView: View {

  // MARK: Lifecycle

  init(_ router: ChangePinCodeInternalRoutes) {
    _viewModel = State(initialValue: Container.shared.newPinCodeViewModel(router))
  }

  // MARK: Internal

  var body: some View {
    NewPinCodeForm(
      pinCode: $viewModel.pinCode,
      placeholder: L10n.settingsGeneralSecurityPrivacyChangePasswordNewPasswordPlaceholder,
      message: L10n.tkOnboardingPasswordInputSubtitle,
      errorMessage: viewModel.errorMessage,
      isSubmitEnabled: viewModel.isSubmitEnabled,
      onSubmit: viewModel.submit)
      .navigationTitle(L10n.settingsGeneralSecurityPrivacyChangePasswordNewPasswordScreenTitle)
      .toast($viewModel.toast, type: .error)
  }

  // MARK: Private

  @State private var viewModel: NewPinCodeViewModel

}
