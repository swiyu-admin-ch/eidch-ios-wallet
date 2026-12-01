import SwiftUI

struct OnboardingDestinationView: View {

  // MARK: Lifecycle

  init(destination: OnboardingDestinations) {
    self.destination = destination
  }

  // MARK: Internal

  var body: some View {
    switch destination {
    case .welcomeIntroduction:
      WelcomeIntroductionView()
    case .securityIntroduction:
      SecurityIntroductionView()
    case .activitiesIntroduction:
      ActivitiesIntroductionView()
    case .credentialIntroduction:
      CredentialIntroductionView()
    case .privacyPermission:
      PrivacyPermissionView()
    case .pinCodeInformation:
      PinCodeInformationView()
    case .pinCode:
      PinCodeView()
    case .pinCodeConfirmation:
      PinCodeConfirmationView()
    case .biometrics:
      BiometricsView()
    case .setup:
      SetupView()
    case .setupError(let errorEvent):
      CompletionErrorView(errorEvent: errorEvent)
    case .completed:
      CompletionView()
    }
  }

  // MARK: Private

  private let destination: OnboardingDestinations

}
