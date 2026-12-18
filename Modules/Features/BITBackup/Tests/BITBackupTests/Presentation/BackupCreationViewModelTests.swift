// swiftlint:disable implicitly_unwrapped_optional
import BITCore
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnalytics
@testable import BITBackup
@testable import BITTestingCore

@MainActor
@Suite(.container)
struct BackupCreationViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    success()
    viewModel = BackupCreationViewModel(recoveryKey: recoveryKey)
  }

  // MARK: Internal

  @Test
  func onAppear_success() async {
    await viewModel.onAppear()

    #expect(viewModel.state == .result(backupURL))
    #expect(createBackupUseCase.callAsFunctionRecoveryKeyReceivedRecoveryKey == recoveryKey)
    #expect(!deleteBackupUseCase.callAsFunctionCalled)
  }

  @Test
  func onAppear_throws_showsBackupError() async throws {
    createBackupUseCase.callAsFunctionRecoveryKeyThrowableError = TestingError.error

    await viewModel.onAppear()

    let event = try #require(analytics.logErrorEventReceivedErrorEvent as? AppErrorEvent)
    #expect(viewModel.state == .error(.backupCreation(event)))
    #expect(event.error() as? TestingError == .error)
  }

  @Test
  func finish_deletesBackupAndReturnsToBackup() async {
    await viewModel.onAppear()

    viewModel.finish()

    #expect(deleteBackupUseCase.callAsFunctionReceivedUrl == backupURL)
    #expect(viewModel.shouldReturnToBackup)
  }

  @Test
  func finish_createBackupError_errorState() async {
    createBackupUseCase.callAsFunctionRecoveryKeyThrowableError = TestingError.error
    await viewModel.onAppear()
    let errorState = viewModel.state

    viewModel.finish()

    #expect(!deleteBackupUseCase.callAsFunctionCalled)
    #expect(!viewModel.shouldReturnToBackup)
    #expect(viewModel.state == errorState)
  }

  // MARK: Private

  private let recoveryKey = "recovery-key"
  private let backupURL = URL(fileURLWithPath: "/backup.wbak")
  private var createBackupUseCase: CreateBackupUseCaseProtocolSpy!
  private var deleteBackupUseCase: DeleteBackupUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!
  private var viewModel: BackupCreationViewModel!

  private mutating func registerMocks() {
    let createBackupUseCase = CreateBackupUseCaseProtocolSpy()
    let deleteBackupUseCase = DeleteBackupUseCaseProtocolSpy()
    let analytics = AnalyticsProtocolSpy()

    self.createBackupUseCase = createBackupUseCase
    self.deleteBackupUseCase = deleteBackupUseCase
    self.analytics = analytics

    Container.shared.createBackupUseCase.register { createBackupUseCase }
    Container.shared.deleteBackupUseCase.register { deleteBackupUseCase }
    Container.shared.analytics.register { analytics }
  }

  private mutating func success() {
    createBackupUseCase.callAsFunctionRecoveryKeyReturnValue = backupURL
  }
}
