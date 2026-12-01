// swiftlint:disable implicitly_unwrapped_optional
import BITL10n
import FactoryKit
import FactoryTesting
import Testing
@testable import BITAnalytics
@testable import BITBackup
@testable import BITCore
@testable import BITTestingCore

@MainActor
@Suite(.container)
struct BackupRecoveryKeyConfirmationViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    getRecoveryKeyUseCase.callAsFunctionReturnValue = recoveryKey
    viewModel = BackupRecoveryKeyConfirmationViewModel()
  }

  // MARK: Internal

  @Test
  func submit_emptyInput_submitDisabled() async {
    await viewModel.onAppear()

    viewModel.submit()

    #expect(!viewModel.isSubmitEnabled)
    #expect(!viewModel.isConfirmed)
  }

  @Test
  func submit_correctRecoveryKey_success() async {
    await viewModel.onAppear()

    viewModel.recoveryKeyInput = recoveryKey

    #expect(viewModel.isSubmitEnabled)
    #expect(viewModel.errorMessage == nil)

    viewModel.submit()

    #expect(viewModel.isConfirmed)
  }

  @Test
  func submit_wrongRecoveryKey_showsError() async {
    await viewModel.onAppear()
    viewModel.recoveryKeyInput = recoveryKey.lowercased()

    viewModel.submit()

    #expect(analytics.logErrorEventCallsCount == 0)
    #expect(viewModel.errorMessage == L10n.tkBackupConfirmRecoveryKeyInputError(BackupError.recoveryKeyMismatch.code))
    #expect(!viewModel.isConfirmed)
  }

  @Test
  func onAppear_getRecoveryKeyThrows_logsAndShowsError() async throws {
    getRecoveryKeyUseCase.callAsFunctionThrowableError = TestingError.error

    await viewModel.onAppear()

    #expect(analytics.logErrorEventCallsCount == 1)
    let event = try #require(analytics.logErrorEventReceivedErrorEvent as? AppErrorEvent)
    #expect(event.error() as? TestingError == .error)
    #expect(viewModel.errorMessage == L10n.tkErrorGenericPrimaryWithCode(event.displayCode))
  }

  // MARK: Private

  private let recoveryKey = "01234567-89AB-4CDE-8F01-23456789ABCD"

  private var getRecoveryKeyUseCase: GetRecoveryKeyUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!
  private var viewModel: BackupRecoveryKeyConfirmationViewModel!

  private mutating func registerMocks() {
    let getRecoveryKeyUseCase = GetRecoveryKeyUseCaseProtocolSpy()
    let analytics = AnalyticsProtocolSpy()

    self.getRecoveryKeyUseCase = getRecoveryKeyUseCase
    self.analytics = analytics

    Container.shared.getRecoveryKeyUseCase.register { getRecoveryKeyUseCase }
    Container.shared.analytics.register { analytics }
  }
}
