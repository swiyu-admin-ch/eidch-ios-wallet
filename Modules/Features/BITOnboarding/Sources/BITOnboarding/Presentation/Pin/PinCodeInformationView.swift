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
    InformationView {
      InformationHero(image: viewModel.image, background: .image(viewModel.backgroundImage))
    } content: {
      InformationTitle(viewModel.primaryText)
      InformationBody(viewModel.secondaryText)
    } actions: {
      InformationButton(viewModel.buttonLabelText, action: viewModel.nextOnboardingStep)
    }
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
