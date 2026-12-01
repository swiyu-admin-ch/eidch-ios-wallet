import BITL10n
import SwiftUI

public struct PasswordConfirmationView: View {

  // MARK: Lifecycle

  public init(
    viewModel: LoginViewModel,
    title: String,
    message: String,
    onAuthenticated: @escaping @MainActor () -> Void,
    onClose: @escaping @MainActor () -> Void)
  {
    _viewModel = State(initialValue: viewModel)
    self.title = title
    self.message = message
    self.onAuthenticated = onAuthenticated
    self.onClose = onClose
  }

  // MARK: Public

  public var body: some View {
    PinCodeForm(
      pinCode: $viewModel.pinCode,
      placeholder: L10n.globalPasswordBody,
      accessibilityLabel: L10n.tkLoginPasswordAlt,
      message: message,
      errorMessage: viewModel.attempts > 0 ? viewModel.inputFieldMessage : nil,
      attempts: viewModel.attempts,
      isSubmitEnabled: !viewModel.pinCode.isEmpty && viewModel.state == .loginPassword,
      onSubmit: viewModel.pinCodeAuthentication)
      .navigationTitle(title)
      .navigationBarTitleDisplayMode(.inline)
      .onChange(of: viewModel.state, initial: true) {
        if viewModel.state == .authenticated {
          onAuthenticated()
        }
      }
      .onDisappear(perform: onClose)
  }

  // MARK: Private

  @State private var viewModel: LoginViewModel

  private let title: String
  private let message: String
  private let onAuthenticated: @MainActor () -> Void
  private let onClose: @MainActor () -> Void
}
