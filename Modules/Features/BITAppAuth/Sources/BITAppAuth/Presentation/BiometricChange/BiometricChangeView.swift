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
    content
      .onAppear { viewModel.onAppear() }
      .navigationTitle(viewModel.title)
  }

  // MARK: Private

  @Environment(\.colorScheme) private var colorScheme

  @State private var viewModel: BiometricChangeViewModel

  @ViewBuilder
  private var content: some View {
    switch viewModel.state {
    case .password:
      passwordView
    case .disabledBiometrics:
      disabledBiometricsView
    }
  }

  private var passwordView: some View {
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

  private var disabledBiometricsView: some View {
    InformationView {
      InformationHero(
        image: viewModel.biometricType.image,
        background: .color(ThemingAssets.Background.secondary.swiftUIColor))
    } content: {
      InformationTitle(
        L10n.biometricSetupTitle(viewModel.biometricType.text))
      InformationBody(L10n.biometricSetupContent(viewModel.biometricType.text))
    } actions: {
      InformationButton(
        L10n.biometricSetupNoClass3ToSettingsButton,
        action: viewModel.openSettings)
    }
  }

}
