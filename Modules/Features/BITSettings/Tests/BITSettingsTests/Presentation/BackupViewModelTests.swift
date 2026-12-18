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

  @Test(arguments: [true, false])
  func onAppear_credentials_updatesIsWalletEmpty(hasCredentials: Bool) async {
    hasBackupCredentialsUseCase.callAsFunctionReturnValue = hasCredentials
    await viewModel.onAppear()
    hasBackupCredentialsUseCase.callAsFunctionReturnValue = hasCredentials

    await viewModel.onAppear()

    #expect(viewModel.isWalletEmpty == !hasCredentials)
    #expect(hasBackupCredentialsUseCase.callAsFunctionCallsCount == 2)
  }

  @Test
  func onAppear_hasCredentialsThrows_logs() async {
    viewModel.isWalletEmpty = true
    getLastBackupDateUseCase.callAsFunctionReturnValue = previousBackupDate
    hasBackupCredentialsUseCase.callAsFunctionThrowableError = TestingError.error

    await viewModel.onAppear()

    #expect(viewModel.isWalletEmpty == true)
    #expect(viewModel.lastCreatedAt == previousBackupDate)
    #expect(analytics.logErrorEventCallsCount == 1)
    guard case .couldNotGetBackupCredentials(let error) = analytics.logErrorEventReceivedErrorEvent as? BackupViewModel.AnalyticsErrorEvent else {
      Issue.record("Expected a backup credentials error")
      return
    }
    #expect(error as? TestingError == .error)
  }

  @Test
  func onAppear_getLastBackupDateThrows_logs() async {
    viewModel.lastCreatedAt = previousBackupDate
    getLastBackupDateUseCase.callAsFunctionThrowableError = TestingError.error
    hasBackupCredentialsUseCase.callAsFunctionReturnValue = false

    await viewModel.onAppear()

    #expect(viewModel.lastCreatedAt == nil)
    #expect(viewModel.isWalletEmpty == true)
    #expect(analytics.logErrorEventCallsCount == 1)
    guard case .couldNotGetLastBackupDate(let error) = analytics.logErrorEventReceivedErrorEvent as? BackupViewModel.AnalyticsErrorEvent else {
      Issue.record("Expected a last backup date error")
      return
    }
    #expect(error as? TestingError == .error)
  }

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

  // MARK: Private

  private let previousBackupDate = Date(timeIntervalSince1970: 1_700_000_000)

  private var getLastBackupDateUseCase: GetLastBackupDateUseCaseProtocolSpy!
  private var hasBackupCredentialsUseCase: HasBackupCredentialsUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!

  private var viewModel: BackupViewModel!

  private mutating func registerMocks() {
    let getLastBackupDateUseCase = GetLastBackupDateUseCaseProtocolSpy()
    let hasBackupCredentialsUseCase = HasBackupCredentialsUseCaseProtocolSpy()
    let analytics = AnalyticsProtocolSpy()
    getLastBackupDateUseCase.callAsFunctionReturnValue = nil
    hasBackupCredentialsUseCase.callAsFunctionReturnValue = true

    Container.shared.getLastBackupDateUseCase.register { getLastBackupDateUseCase }
    Container.shared.hasBackupCredentialsUseCase.register { hasBackupCredentialsUseCase }
    Container.shared.analytics.register { analytics }

    self.getLastBackupDateUseCase = getLastBackupDateUseCase
    self.hasBackupCredentialsUseCase = hasBackupCredentialsUseCase
    self.analytics = analytics
  }
}
