import NavigatorUI

struct OnboardingCheckpoints: NavigationCheckpoints {

  static var pinCodeInformation: NavigationCheckpoint<Void> {
    checkpoint()
  }

  static var setup: NavigationCheckpoint<Void> {
    checkpoint()
  }
}
