// swiftlint:disable implicitly_unwrapped_optional
import FactoryKit
import Testing
@testable import BITAnalytics
@testable import BITCore
@testable import BITSettings
@testable import BITTestingCore

@MainActor
@Suite(.container)
struct LicencesListViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    viewModel = LicencesListViewModel()
  }

  // MARK: Internal

  @Test
  mutating func initialState() {
    viewModel = LicencesListViewModel()

    #expect(viewModel.state == .loading)
  }

  @Test
  func onAppear_withResults_setsResultsState() {
    let packages = [PackageDependency.Mock.sample]
    fetchPackagesUseCase.executeReturnValue = packages

    viewModel.onAppear()

    #expect(viewModel.state == .results(packages))
    #expect(fetchPackagesUseCase.executeCallsCount == 1)
  }

  @Test
  func onAppear_withoutResults_setsEmptyState() {
    fetchPackagesUseCase.executeReturnValue = []

    viewModel.onAppear()

    #expect(viewModel.state == .empty)
  }

  @Test
  func onAppear_failure_setsErrorStateAndLogs() {
    fetchPackagesUseCase.executeThrowableError = TestingError.error

    viewModel.onAppear()

    guard case .error(let errorEvent) = viewModel.state else {
      Issue.record("Expected error state")
      return
    }
    #expect(errorEvent.error() as? TestingError == .error)

    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedInvocations[0].error() as? TestingError == .error)
  }

  @Test
  func onAppear_whenAlreadyLoaded_doesNothing() {
    let packages = [PackageDependency.Mock.sample]
    fetchPackagesUseCase.executeReturnValue = packages
    viewModel.onAppear()

    viewModel.onAppear()

    #expect(fetchPackagesUseCase.executeCallsCount == 1)
    #expect(viewModel.state == .results(packages))
  }

  @Test
  func onAppear_whenEmpty_doesNothing() {
    fetchPackagesUseCase.executeReturnValue = []

    viewModel.onAppear()
    viewModel.onAppear()

    #expect(fetchPackagesUseCase.executeCallsCount == 1)
    #expect(viewModel.state == .empty)
  }

  @Test
  func onAppear_whenError_doesNothing() {
    fetchPackagesUseCase.executeThrowableError = TestingError.error
    viewModel.onAppear()

    viewModel.onAppear()

    guard case .error(let errorEvent) = viewModel.state else {
      Issue.record("Expected error state")
      return
    }
    #expect(errorEvent.error() as? TestingError == .error)

    #expect(analytics.logErrorEventCallsCount == 1)
  }

  // MARK: Private

  private var fetchPackagesUseCase: FetchPackagesUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!

  private var viewModel: LicencesListViewModel!

  private mutating func registerMocks() {
    let fetchPackagesUseCase = FetchPackagesUseCaseProtocolSpy()
    let analytics = AnalyticsProtocolSpy()
    self.fetchPackagesUseCase = fetchPackagesUseCase
    self.analytics = analytics
    Container.shared.fetchPackagesUseCase.register { fetchPackagesUseCase }
    Container.shared.analytics.register { analytics }
  }
}
