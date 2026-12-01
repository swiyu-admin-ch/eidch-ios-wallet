import BITL10n
import FactoryKit
import SwiftUI

struct CurrentPinCodeView: View {

  // MARK: Lifecycle

  init(_ router: ChangePinCodeInternalRoutes) {
    _viewModel = State(initialValue: Container.shared.currentPinCodeViewModel(router))
  }

  // MARK: Internal

  var body: some View {
    PinCodeForm(
      pinCode: $viewModel.pinCode,
      placeholder: L10n.settingsGeneralSecurityPrivacyChangePasswordCurrentPasswordPlaceholder,
      message: L10n.settingsGeneralSecurityPrivacyChangePasswordCurrentPasswordNote,
      errorMessage: viewModel.errorMessage,
      attempts: viewModel.attempts,
      isSubmitEnabled: viewModel.isSubmitEnabled,
      onSubmit: viewModel.submit)
      .onAppear { viewModel.onAppear() }
      .navigationTitle(L10n.settingsGeneralSecurityPrivacyChangePasswordScreenTitle)
  }

  // MARK: Private

  @State private var viewModel: CurrentPinCodeViewModel

}
