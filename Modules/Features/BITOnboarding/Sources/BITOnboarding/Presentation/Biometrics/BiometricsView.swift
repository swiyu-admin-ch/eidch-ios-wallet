import BITL10n
import BITTheming
import FactoryKit
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - BiometricsView

struct BiometricsView: View {

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case content = "biometricsViewContent"
  }

  var body: some View {
    InformationView {
      InformationHero(image: viewModel.image, background: .image(ThemingAssets.Gradient.gradient4.swiftUIImage))
    } content: {
      main
    } actions: {
      InformationButton(
        L10n.tkGlobalContinue,
        alt: L10n.tkGlobalContinue,
        hint: L10n.tkGlobalExternalLinkHint)
      {
        Task {
          await viewModel.primaryAction()
        }
      }
    }
    .onAppear {
      viewModel.checkBiometricStatus()
    }
    .popup(isPresented: $viewModel.isErrorPresented) {
      if let errorEvent = viewModel.errorEvent {
        Notification(
          systemImageName: "exclamationmark.triangle",
          imageColor: ThemingAssets.Brand.Core.swissRed.swiftUIColor,
          content: errorEvent.error().localizedDescription + " (\(errorEvent.displayCode))",
          contentColor: ThemingAssets.Brand.Core.swissRed.swiftUIColor,
          closeAction: {
            viewModel.hideError()
          })
          .padding(.horizontal, .x4)
          .environment(\.colorScheme, .light)
          .accessibilityElement(children: .combine)
          .accessibilitySortPriority(10)
          .accessibilityHidden(!viewModel.isErrorPresented)
          .accessibilityFocused($errorFocusedState)
          .onAppear {
            errorFocusedState = viewModel.isErrorPresented
          }
      }
    } customize: {
      $0.type(.floater())
        .appearFrom(.bottomSlide)
        .closeOnTap(true)
        .autohideIn(UIAccessibility.isVoiceOverRunning ? nil : viewModel.autoHideErrorDelay)
        .animation(Constants.errorAnimation)
    }
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
    .navigate(to: $viewModel.destination)
    .backButton(returningTo: OnboardingCheckpoints.pinCodeInformation)
  }

  // MARK: Private

  private enum Constants {
    static let errorAnimation = Animation.interpolatingSpring(stiffness: 500, damping: 30)
  }

  @AccessibilityFocusState private var errorFocusedState: Bool

  @InjectedObservable(\.biometricsViewModel) private var viewModel: BiometricsViewModel
}

// MARK: - Components

extension BiometricsView {

  private var main: some View {
    VStack(alignment: .leading, spacing: .x6) {
      InformationTitle(
        viewModel.primaryText)

      InformationBody(viewModel.secondaryText)

      InformationCaption(viewModel.tertiaryText)
    }
    .frame(maxWidth: .infinity)
    .padding(.bottom)
  }

}

#Preview {
  BiometricsView()
}
