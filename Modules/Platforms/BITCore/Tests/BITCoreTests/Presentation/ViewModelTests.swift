import FactoryKit
import Testing
@testable import BITAnalytics
@testable import BITCore
@testable import BITTestingCore

// MARK: - ViewModelTests

@MainActor
@Suite(.container)
struct ViewModelTests {

  // MARK: Lifecycle

  init() {
    let analytics = AnalyticsProtocolSpy()

    Container.shared.analytics.register { analytics }
    self.analytics = analytics

    viewModel = TestScreenViewModel()
  }

  // MARK: Internal

  @Test
  func log_whenRegularError_logsUnknownAppErrorAndReturnsDisplayCode() {
    let result = viewModel.log(UnknownError.test)

    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(result.displayCode.hasPrefix("TSZZ000-"))

    let event = analytics.logErrorEventReceivedErrorEvent
    let loggedError = event?.error()

    guard case .unknown(let underlyingError) = loggedError as? CommonAppError else {
      Issue.record("Expected CommonAppError.unknown")
      return
    }

    #expect(underlyingError as? UnknownError == .test)
  }

  @Test
  func log_whenAppError_logsAppErrorAndReturnsDisplayCode() {
    let error = TestAppError.test

    let result = viewModel.log(error)

    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(result.displayCode.hasPrefix("TSAB100-"))

    let event = analytics.logErrorEventReceivedErrorEvent

    guard let loggedError = event?.error() as? TestAppError else {
      Issue.record("Expected CommonAppError")
      return
    }

    #expect(loggedError == error)
  }

  @Test
  func log_longViewModelName_fullPrefix() {
    let error = TestAppError.test
    let viewModel = TestScreenVeryLargeNameViewModel()

    let result = viewModel.log(error)

    #expect(result.displayCode.hasPrefix("TSVLNAB100-"))
  }

  @Test
  func log_onlyUppercaseViewModelName_uppercasePrefix() {
    let error = TestAppError.test
    let viewModel = TESTViewModel()

    let result = viewModel.log(error)

    #expect(result.displayCode.hasPrefix("TESTAB100-"))
  }

  // MARK: Private

  private final class TestScreenViewModel: ViewModel {}
  private final class TestScreenVeryLargeNameViewModel: ViewModel {}
  private final class TESTViewModel: ViewModel {}

  private let analytics: AnalyticsProtocolSpy
  private let viewModel: TestScreenViewModel

}

// MARK: - TestAppError

private enum TestAppError: AppError {
  case test

  var code: String {
    switch self {
    case .test: "AB100"
    }
  }
}

// MARK: - UnknownError

private enum UnknownError: Error {
  case test
}
