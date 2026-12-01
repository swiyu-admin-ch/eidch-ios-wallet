import BITTheming
import FactoryKit
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - PinCodeInformationView

struct PinCodeInformationView: View {

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case content = "pinCodeInformationContent"
  }

  var body: some View {
    InformationView(
      image: viewModel.image,
      backgroundImage: viewModel.backgroundImage,
      content: {
        DefaultInformationContentView(
          primary: viewModel.primaryText,
          secondary: viewModel.secondaryText)
      },
      footer: {
        DefaultInformationFooterView(
          primaryButtonLabel: viewModel.buttonLabelText,
          primaryButtonAction: viewModel.nextOnboardingStep)
      })
      .onAppear {
        viewModel.onAppear()
      }
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
      .navigationCheckpoint(OnboardingCheckpoints.pinCodeInformation)
      .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @InjectedObservable(\.pinCodeInformationViewModel) private var viewModel: PinCodeInformationViewModel

}
