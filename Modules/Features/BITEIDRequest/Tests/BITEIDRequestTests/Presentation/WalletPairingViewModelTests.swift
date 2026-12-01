import BITCore
import FactoryKit
import Testing
@testable import BITEIDRequest
@testable import BITTestingCore

@MainActor
struct WalletPairingViewModelTests {

  // MARK: Lifecycle

  init() {
    let pairWalletUseCase = PairWalletUseCaseProtocolSpy()
    pairWalletUseCase.executeForReturnValue = mockPairingId
    self.pairWalletUseCase = pairWalletUseCase

    let startOnlineSessionUseCase = StartOnlineSessionUseCaseProtocolSpy()
    self.startOnlineSessionUseCase = startOnlineSessionUseCase

    let resetRequestCasePairingUseCase = ResetRequestCasePairingUseCaseProtocolSpy()
    self.resetRequestCasePairingUseCase = resetRequestCasePairingUseCase

    let saveWalletPairingIdUseCase = SaveWalletPairingIdUseCaseProtocolSpy()
    self.saveWalletPairingIdUseCase = saveWalletPairingIdUseCase

    Container.shared.pairWalletUseCase.register { pairWalletUseCase }
    Container.shared.startOnlineSessionUseCase.register { startOnlineSessionUseCase }
    Container.shared.resetRequestCasePairingUseCase.register { resetRequestCasePairingUseCase }
    Container.shared.saveWalletPairingIdUseCase.register { saveWalletPairingIdUseCase }

    viewModel = WalletPairingViewModel(caseId: mockCaseId)
  }

  // MARK: Internal

  @Test
  func initialState() {
    #expect(viewModel.destination == nil)
    #expect(!viewModel.isPairing)
  }

  @Test
  func primaryAction_success() async {
    await viewModel.primaryAction()

    if case .avIdentityCheck(let caseId) = viewModel.destination {
      #expect(caseId == mockCaseId)
    } else {
      Issue.record("Expected destination to be .avIdentityCheck")
    }

    #expect(startOnlineSessionUseCase.executeForCallsCount == 1)
    #expect(startOnlineSessionUseCase.executeForReceivedCaseId == mockCaseId)

    #expect(resetRequestCasePairingUseCase.callAsFunctionForCallsCount == 1)
    #expect(resetRequestCasePairingUseCase.callAsFunctionForReceivedCaseId == mockCaseId)

    #expect(pairWalletUseCase.executeForCallsCount == 1)
    #expect(pairWalletUseCase.executeForReceivedCaseId == mockCaseId)

    #expect(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCallsCount == 1)
    #expect(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseReceivedArguments?.pairingId == mockPairingId)
    #expect(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseReceivedArguments?.forRequestCase == mockCaseId)
  }

  @Test
  func primaryAction_startOnlineSessionThrowsError_routeToError() async {
    startOnlineSessionUseCase.executeForThrowableError = TestingError.error

    await viewModel.primaryAction()

    assertError(TestingError.error)
    #expect(resetRequestCasePairingUseCase.callAsFunctionForCallsCount == 1)
    #expect(!pairWalletUseCase.executeForCalled)
    #expect(!saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCalled)
  }

  @Test
  func primaryAction_resetRequestCasePairingThrowsError_routeToError() async {
    resetRequestCasePairingUseCase.callAsFunctionForThrowableError = TestingError.error

    await viewModel.primaryAction()

    assertError(TestingError.error)
    #expect(!startOnlineSessionUseCase.executeForCalled)
    #expect(!pairWalletUseCase.executeForCalled)
    #expect(!saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCalled)
  }

  @Test
  func primaryAction_pairWalletThrowsError_routeToError() async {
    pairWalletUseCase.executeForThrowableError = TestingError.error

    await viewModel.primaryAction()

    assertError(TestingError.error)
    #expect(!saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCalled)
  }

  @Test
  func primaryAction_saveWalletPairingIdThrowsError_routeToError() async {
    saveWalletPairingIdUseCase.callAsFunctionForRequestCaseThrowableError = TestingError.error

    await viewModel.primaryAction()

    assertError(TestingError.error)
    #expect(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCallsCount == 1)
    #expect(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseReceivedArguments?.pairingId == mockPairingId)
    #expect(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseReceivedArguments?.forRequestCase == mockCaseId)
  }

  @Test
  func secondaryAction_success() async {
    await viewModel.secondaryAction()

    if case .walletPairingList(let caseId) = viewModel.destination {
      #expect(caseId == mockCaseId)
    } else {
      Issue.record("Expected destination to be .walletPairingList")
    }

    #expect(startOnlineSessionUseCase.executeForCallsCount == 1)
    #expect(startOnlineSessionUseCase.executeForReceivedCaseId == mockCaseId)

    #expect(resetRequestCasePairingUseCase.callAsFunctionForCallsCount == 1)
    #expect(resetRequestCasePairingUseCase.callAsFunctionForReceivedCaseId == mockCaseId)

    #expect(!pairWalletUseCase.executeForCalled)
    #expect(!saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCalled)
  }

  @Test
  func secondaryAction_startOnlineSessionThrowsError_routeToError() async {
    startOnlineSessionUseCase.executeForThrowableError = TestingError.error

    await viewModel.secondaryAction()

    assertError(TestingError.error)
    #expect(resetRequestCasePairingUseCase.callAsFunctionForCallsCount == 1)
    #expect(!pairWalletUseCase.executeForCalled)
    #expect(!saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCalled)
  }

  @Test
  func secondaryAction_resetRequestCasePairingThrowsError_routeToError() async {
    resetRequestCasePairingUseCase.callAsFunctionForThrowableError = TestingError.error

    await viewModel.secondaryAction()

    assertError(TestingError.error)
    #expect(!startOnlineSessionUseCase.executeForCalled)
    #expect(!pairWalletUseCase.executeForCalled)
    #expect(!saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCalled)
  }

  @Test
  func secondaryAction_startOnlineSessionThrowsInvalidStateError_routeToError() async {
    startOnlineSessionUseCase.executeForThrowableError = SIDRepositoryError.invalidState

    await viewModel.secondaryAction()

    assertError(SIDRepositoryError.invalidState)
  }

  // MARK: Private

  private let mockCaseId = "mockCaseId"
  private let mockPairingId = "mockPairingId"

  private let viewModel: WalletPairingViewModel
  private let pairWalletUseCase: PairWalletUseCaseProtocolSpy
  private let startOnlineSessionUseCase: StartOnlineSessionUseCaseProtocolSpy
  private let resetRequestCasePairingUseCase: ResetRequestCasePairingUseCaseProtocolSpy
  private let saveWalletPairingIdUseCase: SaveWalletPairingIdUseCaseProtocolSpy

  private func assertError(_ error: some AppError) {
    #expect(viewModel.destination == .error(.retry(AppErrorEvent(from: error), { _ in })))
  }
}
