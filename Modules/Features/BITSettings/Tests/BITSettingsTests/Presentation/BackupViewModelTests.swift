// swiftlint:disable implicitly_unwrapped_optional
import BITBackup
import FactoryKit
import Foundation
import Testing
@testable import BITAnalytics
@testable import BITSettings
@testable import BITTestingCore

@MainActor
@Suite(.container)
struct BackupViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    viewModel = BackupViewModel()
  }

  // MARK: Internal

  @Test
  func onAppear_lastCreatedAt_updates() async {
    let date = Date(timeIntervalSince1970: 1_750_000_000)
    viewModel.lastCreatedAt = previousBackupDate
    getLastBackupDateUseCase.callAsFunctionReturnValue = date

    await viewModel.onAppear()

    #expect(viewModel.lastCreatedAt == date)
    #expect(getLastBackupDateUseCase.callAsFunctionCallsCount == 1)
    #expect(!analytics.logErrorEventCalled)
  }

  @Test
  func onAppear_withoutLastCreatedAt_updates() async {
    getLastBackupDateUseCase.callAsFunctionReturnValue = nil

    await viewModel.onAppear()

    #expect(viewModel.lastCreatedAt == nil)
  }

  @Test
  func onAppear_lastBackupDateThrows_logError() async {
    viewModel.lastCreatedAt = previousBackupDate
    getLastBackupDateUseCase.callAsFunctionThrowableError = TestingError.error

    await viewModel.onAppear()

    #expect(viewModel.lastCreatedAt == nil)
    #expect(analytics.logErrorEventCallsCount == 1)
  }

  // MARK: Private

  private let previousBackupDate = Date(timeIntervalSince1970: 1_700_000_000)

  private var getLastBackupDateUseCase: GetLastBackupDateUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!

  private var viewModel: BackupViewModel!

  private mutating func registerMocks() {
    let getLastBackupDateUseCase = GetLastBackupDateUseCaseProtocolSpy()
    let analytics = AnalyticsProtocolSpy()

    Container.shared.getLastBackupDateUseCase.register { getLastBackupDateUseCase }
    Container.shared.analytics.register { analytics }

    self.getLastBackupDateUseCase = getLastBackupDateUseCase
    self.analytics = analytics
  }
}
