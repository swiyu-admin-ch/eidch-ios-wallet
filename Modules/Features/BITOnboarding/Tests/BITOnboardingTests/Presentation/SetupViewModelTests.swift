import FactoryKit
import Foundation
import Spyable
import Testing
@testable import BITActivity
@testable import BITAppAuth
@testable import BITCore
@testable import BITDataStore
@testable import BITOnboarding
@testable import BITSettings
@testable import BITTestingCore

// MARK: - SetupViewModelTests

@Suite(.container)
@MainActor
struct SetupViewModelTests {

  // MARK: Lifecycle

  init() {
    let registerPinCodeUseCase = RegisterPinCodeUseCaseProtocolSpy()
    let updateAnalyticsStatusUseCase = UpdateAnalyticStatusUseCaseProtocolSpy()
    let setActivityHistoryEnabledUseCase = SetActivityHistoryEnabledUseCaseProtocolSpy()
    let warmDatabaseUseCase = WarmDatabaseUseCaseProtocolSpy()

    Container.shared.registerPinCodeUseCase.register { registerPinCodeUseCase }
    Container.shared.updateAnalyticsStatusUseCase.register { updateAnalyticsStatusUseCase }
    Container.shared.setActivityHistoryEnabledUseCase.register { setActivityHistoryEnabledUseCase }
    Container.shared.warmDatabaseUseCase.register { warmDatabaseUseCase }

    self.registerPinCodeUseCase = registerPinCodeUseCase
    self.updateAnalyticsStatusUseCase = updateAnalyticsStatusUseCase
    self.setActivityHistoryEnabledUseCase = setActivityHistoryEnabledUseCase
    self.warmDatabaseUseCase = warmDatabaseUseCase

    UserDefaults.standard.set(true, forKey: UserDefaultsKey.rootOnboardingIsEnabled.rawValue)

    let context = OnboardingContext()
    Container.shared.onboardingContext.register { context }
    self.context = context
    viewModel = SetupViewModel()
  }

  // MARK: Internal

  @Test
  func run_whenPinCodeIsAvailable_registersPinCodeAndCompletes() async {
    context.pincode = "123456"
    context.analyticsOptIn = true

    await viewModel.run()

    #expect(registerPinCodeUseCase.callAsFunctionPinCodeCallsCount == 1)
    #expect(registerPinCodeUseCase.callAsFunctionPinCodeReceivedPinCode == context.pincode)

    #expect(updateAnalyticsStatusUseCase.callAsFunctionIsAllowedCallsCount == 1)
    #expect(updateAnalyticsStatusUseCase.callAsFunctionIsAllowedReceivedIsAllowed == context.analyticsOptIn)

    #expect(setActivityHistoryEnabledUseCase.callAsFunctionCallsCount == 1)
    #expect(setActivityHistoryEnabledUseCase.callAsFunctionReceivedIsEnabled == true)

    #expect(warmDatabaseUseCase.callAsFunctionCalled)

    #expect(viewModel.destination == .completed)
    #expect(!viewModel.isOnboardingEnabled)
  }

  @Test
  func run_whenPinCodeIsMissing_reportsSetupError() async {
    context.pincode = nil

    await viewModel.run()

    #expect(!registerPinCodeUseCase.callAsFunctionPinCodeCalled)
    #expect(!updateAnalyticsStatusUseCase.callAsFunctionIsAllowedCalled)
    #expect(!setActivityHistoryEnabledUseCase.callAsFunctionCalled)
    #expect(!warmDatabaseUseCase.callAsFunctionCalled)

    #expect(viewModel.destination?.isSetupError == true)
    #expect(viewModel.isOnboardingEnabled)
  }

  @Test
  func run_whenPinCodeRegistrationFails_reportsSetupError() async {
    registerPinCodeUseCase.callAsFunctionPinCodeThrowableError = TestingError.error
    context.pincode = "123456"

    await viewModel.run()

    #expect(registerPinCodeUseCase.callAsFunctionPinCodeCallsCount == 1)
    #expect(!updateAnalyticsStatusUseCase.callAsFunctionIsAllowedCalled)
    #expect(!setActivityHistoryEnabledUseCase.callAsFunctionCalled)
    #expect(!warmDatabaseUseCase.callAsFunctionCalled)

    #expect(viewModel.destination?.isSetupError == true)
    #expect(viewModel.isOnboardingEnabled)
  }

  @Test
  func restartSetup_runsTheSetupAgain() async {
    context.pincode = "123456"

    await viewModel.restartSetup()

    #expect(registerPinCodeUseCase.callAsFunctionPinCodeCalled)
    #expect(updateAnalyticsStatusUseCase.callAsFunctionIsAllowedCalled)
    #expect(setActivityHistoryEnabledUseCase.callAsFunctionCalled)
    #expect(warmDatabaseUseCase.callAsFunctionCalled)

    #expect(!viewModel.isOnboardingEnabled)
    #expect(viewModel.destination == .completed)
  }

  // MARK: Private

  private let viewModel: SetupViewModel
  private let context: OnboardingContext
  private let registerPinCodeUseCase: RegisterPinCodeUseCaseProtocolSpy
  private let updateAnalyticsStatusUseCase: UpdateAnalyticStatusUseCaseProtocolSpy
  private let setActivityHistoryEnabledUseCase: SetActivityHistoryEnabledUseCaseProtocolSpy
  private let warmDatabaseUseCase: WarmDatabaseUseCaseProtocolSpy

}

// MARK: - OnboardingDestinations + isSetupError

extension OnboardingDestinations {
  fileprivate var isSetupError: Bool {
    if case .setupError = self { return true }
    return false
  }
}
