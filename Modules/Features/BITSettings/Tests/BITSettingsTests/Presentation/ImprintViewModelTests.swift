// swiftlint:disable implicitly_unwrapped_optional
import FactoryKit
import Testing
@testable import BITAnalytics
@testable import BITAppInfo
@testable import BITSettings
@testable import BITTestingCore

@MainActor
@Suite(.container)
struct ImprintViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    createSuccessState()
    viewModel = ImprintViewModel()
  }

  // MARK: Internal

  @Test
  func onAppear_success() {
    viewModel.onAppear()

    #expect(viewModel.appVersion == version)
    #expect(viewModel.buildNumber == String(buildNumber))

    #expect(!analytics.logErrorEventCalled)
  }

  @Test
  func onAppear_appVersionThrows_logsError() {
    getAppVersionUseCase.callAsFunctionThrowableError = TestingError.error

    viewModel.onAppear()

    #expect(viewModel.appVersion == "0.0.0")
    #expect(viewModel.buildNumber == String(buildNumber))

    #expect(analytics.logErrorEventCallsCount == 1)

    assertAnalyticsEvent {
      if case .couldNotGetVersion = $0 { true } else { false }
    }
  }

  @Test
  func onAppear_buildNumberThrows_logsError() {
    getBuildNumberUseCase.callAsFunctionThrowableError = TestingError.error

    viewModel.onAppear()

    #expect(viewModel.appVersion == version)
    #expect(viewModel.buildNumber == "0")

    #expect(analytics.logErrorEventCallsCount == 1)

    assertAnalyticsEvent {
      if case .couldNotGetBuildNumber = $0 { true } else { false }
    }
  }

  @Test
  func onAppear_bothThrow_logsBothErrors() {
    getAppVersionUseCase.callAsFunctionThrowableError = TestingError.error
    getBuildNumberUseCase.callAsFunctionThrowableError = TestingError.error

    viewModel.onAppear()

    #expect(viewModel.appVersion == "0.0.0")
    #expect(viewModel.buildNumber == "0")

    #expect(analytics.logErrorEventCallsCount == 2)

    assertAnalyticsEvent {
      if case .couldNotGetVersion = $0 { true } else { false }
    }
    assertAnalyticsEvent(index: 1) {
      if case .couldNotGetBuildNumber = $0 { true } else { false }
    }
  }

  // MARK: Private

  private let version = "1.2.3"
  private let buildNumber = 1234

  private var getAppVersionUseCase: GetAppVersionUseCaseProtocolSpy!
  private var getBuildNumberUseCase: GetBuildNumberUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!

  private var viewModel: ImprintViewModel!

  private mutating func registerMocks() {
    let getAppVersionUseCase = GetAppVersionUseCaseProtocolSpy()
    let getBuildNumberUseCase = GetBuildNumberUseCaseProtocolSpy()
    let analytics = AnalyticsProtocolSpy()

    self.getAppVersionUseCase = getAppVersionUseCase
    self.getBuildNumberUseCase = getBuildNumberUseCase
    self.analytics = analytics

    Container.shared.getAppVersionUseCase.register { getAppVersionUseCase }
    Container.shared.getBuildNumberUseCase.register { getBuildNumberUseCase }
    Container.shared.analytics.register { analytics }
  }

  private func createSuccessState() {
    getAppVersionUseCase.callAsFunctionReturnValue = Version(version)
    getBuildNumberUseCase.callAsFunctionReturnValue = buildNumber
  }

  private func assertAnalyticsEvent(index: Int = 0, matches predicate: (ImprintViewModel.AnalyticsErrorEvent) -> Bool) {
    guard
      let event = analytics.logErrorEventReceivedInvocations[index] as? ImprintViewModel.AnalyticsErrorEvent
    else {
      Issue.record("No analytics event")
      return
    }

    #expect(predicate(event))
    #expect(event.error() as? TestingError == .error)
  }
}
