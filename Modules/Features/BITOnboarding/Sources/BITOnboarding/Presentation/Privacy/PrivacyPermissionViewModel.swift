import BITCore
import BITL10n
import BITSettings
import FactoryKit
import Foundation
import SwiftUI

@MainActor
@Observable
class PrivacyPermissionViewModel: ViewModel {

  // MARK: Internal

  var destination: OnboardingDestinations?

  func updatePrivacyPolicy(to value: Bool) async {
    context.analyticsOptIn = value
    destination = .pinCodeInformation
  }

  func openPrivacyPolicy(_ openURL: OpenURLAction) {
    guard let url = URL(string: L10n.tkOnboardingAnalyticsTertiaryLinkValue) else { return }
    openURL(url)
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.onboardingContext) private var context

}
