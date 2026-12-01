// swiftlint:disable implicitly_unwrapped_optional
import BITL10n
import FactoryKit
import FactoryTesting
import Foundation
import Testing
import UIKit
@testable import BITAnalytics
@testable import BITBackup
@testable import BITTestingCore

@MainActor
@Suite(.container)
struct BackupRecoveryKeyViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    createSuccessState()
    viewModel = BackupRecoveryKeyViewModel()
  }

  // MARK: Internal

  @Test(arguments: [nil, Date(timeIntervalSince1970: 1_750_000_000)])
  func onAppear_success(lastCreatedAt: Date?) async {
    getLastBackupDateUseCase.callAsFunctionReturnValue = lastCreatedAt

    await viewModel.onAppear()

    #expect(viewModel.state == .result(recoveryKey, hasBackup: lastCreatedAt != nil))
    #expect(viewModel.canRotateRecoveryKey == (lastCreatedAt != nil))
  }

  @Test
  func onAppear_viewOnly_showsKey() async {
    let viewModel = BackupRecoveryKeyViewModel(mode: .viewOnly)

    await viewModel.onAppear()

    #expect(viewModel.state == .result(recoveryKey, hasBackup: true))
  }

  @Test
  func rotateRecoveryKey_success() async {
    await viewModel.onAppear()

    await viewModel.rotateRecoveryKey()

    #expect(viewModel.state == .result(renewedRecoveryKey, hasBackup: true))
  }

  @Test
  func rotateRecoveryKey_throws_logs() async {
    await viewModel.onAppear()
    rotateRecoveryKeyUseCase.callAsFunctionThrowableError = TestingError.error

    await viewModel.rotateRecoveryKey()

    #expect(viewModel.state == .result(recoveryKey, hasBackup: true))
    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedErrorEvent?.error() as? TestingError == .error)
  }

  @Test
  func onAppear_getRecoveryKeyThrows_logs() async {
    getRecoveryKeyUseCase.callAsFunctionThrowableError = TestingError.error

    await viewModel.onAppear()

    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedErrorEvent?.error() as? TestingError == .error)
  }

  @Test
  func onAppear_getLastBackupDateThrows_logs() async {
    getLastBackupDateUseCase.callAsFunctionThrowableError = TestingError.error

    await viewModel.onAppear()

    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedErrorEvent?.error() as? TestingError == .error)
  }

  @Test
  func copyRecoveryKey_success() async {
    defer { UIPasteboard.remove(withName: pasteboard.name) }
    await viewModel.onAppear()

    viewModel.copyRecoveryKey()

    #expect(pasteboard.string == recoveryKey)
    #expect(viewModel.toast?.message == L10n.tkBackupRecoveryKeyCopied)
    #expect(viewModel.toast?.type == .success)
  }

  @Test
  func saveRecoveryKey_success() async {
    await viewModel.onAppear()
    var savedRecoveryKey: String?

    await viewModel.saveRecoveryKey { key in
      savedRecoveryKey = key
    }

    #expect(savedRecoveryKey == recoveryKey)
    #expect(analytics.logErrorEventCallsCount == 0)
  }

  @Test
  func saveRecoveryKey_noRecoveryKey_doesNotSave() async {
    var saveCalled = false

    await viewModel.saveRecoveryKey { _ in
      saveCalled = true
    }

    #expect(!saveCalled)
  }

  @Test
  func saveRecoveryKey_throws_logs() async {
    await viewModel.onAppear()

    await viewModel.saveRecoveryKey { _ in
      throw TestingError.error
    }

    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedErrorEvent?.error() as? TestingError == .error)
  }

  @Test
  func confirmRecoveryKey_navigatesToConfirmation() async {
    await viewModel.onAppear()

    viewModel.confirmRecoveryKey()

    #expect(viewModel.destination == .recoveryKeyConfirmation)
  }

  @Test
  func confirmRecoveryKey_viewOnly_returnsToBackup() async {
    let viewModel = BackupRecoveryKeyViewModel(mode: .viewOnly)
    await viewModel.onAppear()

    viewModel.confirmRecoveryKey()

    #expect(viewModel.shouldReturnToBackup)
  }

  // MARK: Private

  private let recoveryKey = "01234567-89AB-4CDE-8F01-23456789ABCD"
  private let renewedRecoveryKey = "89ABCDEF-0123-4567-89AB-CDEF01234567"

  private var getRecoveryKeyUseCase: GetRecoveryKeyUseCaseProtocolSpy!
  private var getLastBackupDateUseCase: GetLastBackupDateUseCaseProtocolSpy!
  private var rotateRecoveryKeyUseCase: RotateRecoveryKeyUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!
  private var pasteboard: UIPasteboard!

  private var viewModel: BackupRecoveryKeyViewModel!

  private mutating func registerMocks() {
    let getRecoveryKeyUseCase = GetRecoveryKeyUseCaseProtocolSpy()
    let getLastBackupDateUseCase = GetLastBackupDateUseCaseProtocolSpy()
    let rotateRecoveryKeyUseCase = RotateRecoveryKeyUseCaseProtocolSpy()
    let analytics = AnalyticsProtocolSpy()
    let pasteboard = UIPasteboard.withUniqueName()

    self.getRecoveryKeyUseCase = getRecoveryKeyUseCase
    self.getLastBackupDateUseCase = getLastBackupDateUseCase
    self.rotateRecoveryKeyUseCase = rotateRecoveryKeyUseCase
    self.analytics = analytics
    self.pasteboard = pasteboard

    Container.shared.getRecoveryKeyUseCase.register { getRecoveryKeyUseCase }
    Container.shared.getLastBackupDateUseCase.register { getLastBackupDateUseCase }
    Container.shared.rotateRecoveryKeyUseCase.register { rotateRecoveryKeyUseCase }
    Container.shared.analytics.register { analytics }
    Container.shared.backupPasteboard.register { pasteboard }
  }

  private func createSuccessState() {
    getRecoveryKeyUseCase.callAsFunctionReturnValue = recoveryKey
    getLastBackupDateUseCase.callAsFunctionReturnValue = Date(timeIntervalSince1970: 1_750_000_000)
    rotateRecoveryKeyUseCase.callAsFunctionReturnValue = renewedRecoveryKey
  }
}
