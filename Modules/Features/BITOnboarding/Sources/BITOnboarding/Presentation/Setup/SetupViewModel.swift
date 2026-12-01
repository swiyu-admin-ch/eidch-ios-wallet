import BITAppAuth
import BITCore
import BITDataStore
import BITSettings
import Combine
import FactoryKit
import Foundation
import SwiftUI

// MARK: - SetupViewModel

@MainActor
@Observable
class SetupViewModel: ViewModel {

  // MARK: Internal

  override var errorPrefix: String {
    "SE"
  }

  @ObservationIgnored @AppStorage(UserDefaultsKey.rootOnboardingIsEnabled.rawValue) var isOnboardingEnabled = true

  var isAnimating = true

  var destination: OnboardingDestinations?

  func run() async {
    do {
      withAnimation {
        isAnimating = true
      }
      guard let pincode = context.pincode else {
        let errorEvent = log(SetupViewModelError.missingPinCode)
        isAnimating = false
        destination = .setupError(errorEvent: errorEvent)
        return
      }
      try registerPinCodeUseCase(pinCode: pincode)
      await updateAnalyticsStatusUseCase(isAllowed: context.analyticsOptIn)
      try setActivityHistoryEnabledUseCase(true)
      isOnboardingEnabled = false

      await warmDatabaseUseCase()
      destination = .completed
    } catch {
      let errorEvent = log(error)
      isAnimating = false
      destination = .setupError(errorEvent: errorEvent)
    }
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.onboardingContext) private var context
  @ObservationIgnored @Injected(\.registerPinCodeUseCase) private var registerPinCodeUseCase
  @ObservationIgnored @Injected(\.updateAnalyticsStatusUseCase) private var updateAnalyticsStatusUseCase
  @ObservationIgnored @Injected(\.setActivityHistoryEnabledUseCase) private var setActivityHistoryEnabledUseCase
  @ObservationIgnored @Injected(\.warmDatabaseUseCase) private var warmDatabaseUseCase: WarmDatabaseUseCaseProtocol
}

// MARK: - Restart

extension SetupViewModel {

  func restartSetup() async {
    await run()
  }

}

// MARK: - SetupViewModelError

private enum SetupViewModelError: String, AppError {
  case missingPinCode = "SM000"

  var failureReason: String? {
    switch self {
    case .missingPinCode: "No pin code found during setup of app"
    }
  }
}
