import BITL10n
import FactoryKit
import Foundation
import SwiftUI

struct ConfirmNewPinCodeView: View {

  // MARK: Lifecycle

  init(_ router: ChangePinCodeInternalRoutes) {
    _viewModel = State(initialValue: Container.shared.confirmNewPinCodeViewModel(router))
  }

  // MARK: Internal

  var body: some View {
    PinCodeForm(
      pinCode: $viewModel.pinCode,
      placeholder: L10n.settingsGeneralSecurityPrivacyChangePasswordNewPasswordConfirmationPlaceholder,
      message: L10n.settingsGeneralSecurityPrivacyChangePasswordNewPasswordConfirmationNote,
      errorMessage: viewModel.errorMessage,
      attempts: viewModel.attempts,
      textContentType: .newPassword,
      isSubmitEnabled: viewModel.isSubmitEnabled,
      onSubmit: viewModel.submit)
      .navigationTitle(L10n.settingsGeneralSecurityPrivacyChangePasswordNewPasswordTitle)
  }

  // MARK: Private

  @State private var viewModel: ConfirmNewPinCodeViewModel

}
