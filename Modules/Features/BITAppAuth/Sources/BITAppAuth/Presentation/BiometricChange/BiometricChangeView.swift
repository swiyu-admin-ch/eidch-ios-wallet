import BITL10n
import BITTheming
import FactoryKit
import SwiftUI

struct BiometricChangeView: View {

  // MARK: Lifecycle

  init(_ router: BiometricChangeRouterRoutes) {
    _viewModel = State(initialValue: Container.shared.biometricChangeViewModel(router))
  }

  // MARK: Internal

  var body: some View {
    content()
      .onAppear { viewModel.onAppear() }
      .navigationTitle(viewModel.title)
  }

  // MARK: Private

  @Environment(\.colorScheme) private var colorScheme

  @State private var viewModel: BiometricChangeViewModel

  @ViewBuilder
  private func content() -> some View {
    switch viewModel.state {
    case .password:
      passwordView()
    case .disabledBiometrics:
      disabledBiometricsView()
    }
  }

  private func passwordView() -> some View {
    PinCodeForm(
      pinCode: $viewModel.pinCode,
      placeholder: L10n.globalPasswordBody,
      accessibilityLabel: L10n.settingsGeneralSecurityPrivacyBiometricsCurrentPasswordNote,
      message: viewModel.inputFieldMessage,
      attempts: viewModel.attempts,
      isSubmitEnabled: viewModel.isSubmitEnabled,
      onSubmit: {
        Task {
          await viewModel.submit()
        }
      })
  }

  private func disabledBiometricsView() -> some View {
    InformationView(
      image: viewModel.biometricType.image,
      backgroundColor: ThemingAssets.Background.secondary.swiftUIColor,
      content: {
        DefaultInformationContentView(
          primary: L10n.biometricSetupTitle(viewModel.biometricType.text),
          secondary: L10n.biometricSetupContent(viewModel.biometricType.text))
      },
      footer: {
        DefaultInformationFooterView(
          primaryButtonLabel: L10n.biometricSetupNoClass3ToSettingsButton,
          primaryButtonAction: viewModel.openSettings)
      })
  }

}
