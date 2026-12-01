import BITCore
import NavigatorUI
import SwiftUI

// MARK: - OnboardingDestinations

enum OnboardingDestinations: NavigationDestination {
  case welcomeIntroduction
  case securityIntroduction
  case activitiesIntroduction
  case credentialIntroduction

  case privacyPermission

  case pinCodeInformation
  case pinCode
  case pinCodeConfirmation

  case biometrics

  case setup
  case setupError(errorEvent: AppErrorEvent)
  case completed

  // MARK: Internal

  var body: some View {
    OnboardingDestinationView(destination: self)
  }

}
