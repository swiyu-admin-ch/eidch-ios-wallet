import BITCore
import FactoryKit
import XCTest
@testable import BITAppInfo
@testable import BITCredentialShared
@testable import BITEIDRequest
@testable import BITEIDRequestShared
@testable import BITL10n
@testable import BITTestingCore
@testable import BITTheming

// swiftlint:disable implicitly_unwrapped_optional force_unwrapping init_with_name force_try

@MainActor
class WalletPairingListViewModelTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()
    registerMocks()
    viewModel = WalletPairingListViewModel(caseId: mockCaseId)
  }

  override func tearDown() async throws {
    Container.shared.reset()
    try await super.tearDown()
  }

  // MARK: - Initial State Tests

  func testInitialState() {
    XCTAssertEqual(viewModel.currentDevicePairingState, .initial)
    XCTAssertTrue(viewModel.isInitialLoading)
    XCTAssertTrue(viewModel.isPrimaryButtonDisabled)
    XCTAssertNil(viewModel.toast)
    XCTAssertEqual(viewModel.pairedDevicesCounter, 0)
    XCTAssertFalse(viewModel.isLimitReached)
    XCTAssertTrue(walletPairingPollingManager.delegate === viewModel)
    XCTAssertFalse(viewModel.isBackButtonHidden)
    XCTAssertNil(viewModel.destination)
    XCTAssertEqual(viewModel.currentDevice, mockDeviceModel)
  }

  // MARK: - Pair Device Tests

  func testPairDevice_otherDevice() async {
    await viewModel.pairDevice(.other)

    if case .walletPairingOffer = viewModel.destination {
      XCTAssert(true)
    } else {
      XCTFail("Expected .walletPairingOffer destination")
    }
  }

  func testPairDevice_otherDevice_clearsToast() async {
    viewModel.toast = Toast("Test message")

    await viewModel.pairDevice(.other)

    XCTAssertNil(viewModel.toast)
  }

  func testPairDevice_currentDevice_success() async {
    setupSuccessfulStatusResponse()

    await viewModel.pairDevice(.current)

    XCTAssertEqual(pairWalletUseCase.executeForCallsCount, 1)
    XCTAssertEqual(pairWalletUseCase.executeForReceivedCaseId, mockCaseId)

    XCTAssertEqual(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCallsCount, 1)
    XCTAssertEqual(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseReceivedArguments?.pairingId, mockPairingId)
    XCTAssertEqual(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseReceivedArguments?.forRequestCase, mockCaseId)

    XCTAssertEqual(walletPairingPollingManager.startPollingForPairingIdReceivedArguments?.caseId, mockCaseId)
    XCTAssertEqual(walletPairingPollingManager.startPollingForPairingIdReceivedArguments?.pairingId, mockPairingId)
  }

  func testPairDevice_currentDevice_setsLoadingState() async {
    setupSuccessfulStatusResponse()

    await viewModel.pairDevice(.current)

    XCTAssertEqual(viewModel.currentDevicePairingState, .loading)
    XCTAssertTrue(walletPairingPollingManager.startPollingForPairingIdCalled)
  }

  func testPairDevice_currentDevice_announcesFetchingDevice() async {
    setupSuccessfulStatusResponse()

    await viewModel.pairDevice(.current)

    XCTAssertEqual(accessibilityFeedback.startAnnouncingCallsCount, 1)
    XCTAssertEqual(accessibilityFeedback.startAnnouncingReceivedMessage, L10n.eidRequestWalletPairingFetchingDeviceAlt)
    XCTAssertFalse(accessibilityFeedback.stopAnnouncingCalled)
  }

  func testPairDevice_currentDevicePairWalletThrows_stopsAnnouncingFetchingDevice() async {
    pairWalletUseCase.executeForThrowableError = TestingError.error

    await viewModel.pairDevice(.current)

    XCTAssertEqual(accessibilityFeedback.startAnnouncingCallsCount, 1)
    XCTAssertEqual(accessibilityFeedback.stopAnnouncingCallsCount, 1)
  }

  func testPairDevice_currentDeviceSaveWalletPairingIdThrows_stopsAnnouncingFetchingDevice() async {
    saveWalletPairingIdUseCase.callAsFunctionForRequestCaseThrowableError = TestingError.error

    await viewModel.pairDevice(.current)

    XCTAssertEqual(accessibilityFeedback.startAnnouncingCallsCount, 1)
    XCTAssertEqual(accessibilityFeedback.stopAnnouncingCallsCount, 1)
  }

  func testPairDevice_currentDevicePairWalletThrows_failure() async {
    pairWalletUseCase.executeForThrowableError = TestingError.error

    await viewModel.pairDevice(.current)

    XCTAssertEqual(viewModel.currentDevicePairingState, .initial)
    XCTAssertFalse(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCalled)
    XCTAssertFalse(walletPairingPollingManager.startPollingForPairingIdCalled)
    XCTAssertTrue(walletPairingPollingManager.resetCalled)
  }

  func testPairDevice_currentDeviceSaveWalletPairingIdThrows_failure() async {
    saveWalletPairingIdUseCase.callAsFunctionForRequestCaseThrowableError = TestingError.error

    await viewModel.pairDevice(.current)

    XCTAssertEqual(viewModel.currentDevicePairingState, .initial)
    XCTAssertEqual(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCallsCount, 1)
    XCTAssertEqual(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseReceivedArguments?.pairingId, mockPairingId)
    XCTAssertEqual(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseReceivedArguments?.forRequestCase, mockCaseId)
    XCTAssertFalse(walletPairingPollingManager.startPollingForPairingIdCalled)
    XCTAssertTrue(walletPairingPollingManager.resetCalled)
  }

  func testPairDevice_currentDeviceMissingCaseId_failure() async {
    context.caseId = nil

    await viewModel.pairDevice(.current)

    XCTAssertEqual(viewModel.currentDevicePairingState, .initial)
    XCTAssertFalse(pairWalletUseCase.executeForCalled)
    XCTAssertFalse(saveWalletPairingIdUseCase.callAsFunctionForRequestCaseCalled)
    XCTAssertFalse(walletPairingPollingManager.startPollingForPairingIdCalled)
    XCTAssertTrue(walletPairingPollingManager.resetCalled)
  }

  // MARK: - Primary Action Tests

  func testPrimaryAction_success() {
    viewModel.primaryAction()

    if case .avIdentityCheck(let caseId) = viewModel.destination {
      XCTAssertEqual(caseId, mockCaseId)
    }
  }

  // MARK: - Close Tests

  func testClose() {
    viewModel.close()

    XCTAssertTrue(walletPairingPollingManager.stopPollingCalled)
  }

  func testStopPolling_stopsAnnouncingFetchingDevice() {
    viewModel.stopPolling()

    XCTAssertTrue(accessibilityFeedback.stopAnnouncingCalled)
  }

  // MARK: - Toast Tests

  func testClearToast() {
    viewModel.toast = Toast("Test message")

    viewModel.clearToast()

    XCTAssertNil(viewModel.toast)
  }

  func testToastAndClearToast_sequence() async {
    setupSuccessfulStatusResponse()
    setupStatusResponse(state: .inTargetWalletPairing, pairedWalletCount: 1, limitReached: false)

    viewModel.didPairWallet()
    XCTAssertNotNil(viewModel.toast)

    await waitForAsyncTask()

    viewModel.clearToast()
    XCTAssertNil(viewModel.toast)

    viewModel.didPairWallet()

    await waitForAsyncTask()
    XCTAssertNotNil(viewModel.toast)
  }

  // MARK: - FetchStatus Tests

  func testFetchStatus_withValidCaseId_success() async {
    setupSuccessfulStatusResponse()

    await viewModel.fetchStatus()

    XCTAssertFalse(viewModel.isInitialLoading)
    XCTAssertTrue(fetchEIDRequestCaseUseCase.executeCaseIdCalled)
    XCTAssertEqual(fetchEIDRequestCaseUseCase.executeCaseIdReceivedCaseId, mockCaseId)
    XCTAssertTrue(fetchEIDRequestStatusUseCase.executeForCalled)
    XCTAssertEqual(fetchEIDRequestStatusUseCase.executeForReceivedCaseId, mockCaseId)
  }

  func testFetchStatus_withNoCaseId_returnsEarly() async {
    context.caseId = nil

    await viewModel.fetchStatus()

    XCTAssertFalse(viewModel.isInitialLoading)
    XCTAssertFalse(fetchEIDRequestCaseUseCase.executeCaseIdCalled)
    XCTAssertFalse(fetchEIDRequestStatusUseCase.executeForCalled)
  }

  func testFetchStatus_withFetchCaseError_showsError() async {
    fetchEIDRequestCaseUseCase.executeCaseIdThrowableError = TestingError.error

    await viewModel.fetchStatus()

    XCTAssertFalse(viewModel.isInitialLoading)
    XCTAssertEqual(viewModel.destination, .error(.close(action: { _ in }, error: AppErrorEvent(from: TestingError.error))))
  }

  func testFetchStatus_withFetchStatusError_showsError() async {
    fetchEIDRequestStatusUseCase.executeForThrowableError = TestingError.error

    await viewModel.fetchStatus()

    XCTAssertFalse(viewModel.isInitialLoading)
    XCTAssertEqual(viewModel.destination, .error(.close(action: { _ in }, error: AppErrorEvent(from: TestingError.error))))
  }

  // MARK: - DidPairWallet Tests

  func testDidPairWallet_withValidCaseId_success() async {
    setupSuccessfulStatusResponse()

    viewModel.didPairWallet()

    XCTAssertEqual(viewModel.toast?.message, L10n.tkEidRequestWalletPairingNotificationSuccess)

    await waitForAsyncTask()

    XCTAssertTrue(fetchEIDRequestStatusUseCase.executeForCalled)

    XCTAssertTrue(viewModel.isBackButtonHidden)
    XCTAssertEqual(viewModel.pairedDevicesCounter, 1)
    XCTAssertTrue(viewModel.isLimitReached)
    XCTAssertFalse(viewModel.isPrimaryButtonDisabled)
  }

  func testDidPairWallet_withNoCaseId() {
    context.caseId = nil

    viewModel.didPairWallet()

    // Toast should still be shown even without case ID
    XCTAssertEqual(viewModel.toast?.message, L10n.tkEidRequestWalletPairingNotificationSuccess)

    XCTAssertFalse(fetchEIDRequestStatusUseCase.executeForCalled)
  }

  func testDidPairWallet_withFetchError_showsErrorDestination() async {
    fetchEIDRequestStatusUseCase.executeForThrowableError = TestingError.error

    viewModel.didPairWallet()

    // Toast should still be shown
    XCTAssertEqual(viewModel.toast?.message, L10n.tkEidRequestWalletPairingNotificationSuccess)

    await waitForAsyncTask()

    XCTAssertTrue(fetchEIDRequestStatusUseCase.executeForCalled)

    // Should show error destination
    if case .error = viewModel.destination {
      XCTAssert(true)
    } else {
      XCTFail("Expected .error destination")
    }
  }

  func testDidPairWallet_withExpireState_presentTimeout() async {
    setupStatusResponse(state: .expired, pairedWalletCount: 1, limitReached: false)

    viewModel.didPairWallet()

    await waitForAsyncTask()

    // Should not update UI for non-inTargetWalletPairing state
    XCTAssertEqual(viewModel.pairedDevicesCounter, 0)
    XCTAssertFalse(viewModel.isLimitReached)
    XCTAssertTrue(viewModel.isPrimaryButtonDisabled)
    XCTAssertEqual(viewModel.destination, .timeout)
  }

  func testDidPairWallet_withReadyForOnlineSessionState_presentTimeout() async {
    setupStatusResponse(state: .readyForOnlineSession, pairedWalletCount: 1, limitReached: false)

    viewModel.didPairWallet()

    await waitForAsyncTask()
    XCTAssertEqual(viewModel.destination, .timeout)
  }

  func testDidPairWallet_withNoTargetWallets_doesNotUpdateUI() async {
    setupStatusResponse(state: .inTargetWalletPairing, pairedWalletCount: 0, limitReached: false)

    viewModel.didPairWallet()

    await waitForAsyncTask()

    XCTAssertFalse(viewModel.isBackButtonHidden)
    XCTAssertEqual(viewModel.pairedDevicesCounter, -1) // -1 because the requestCase contains a deferred credential
    XCTAssertFalse(viewModel.isLimitReached)
    XCTAssertTrue(viewModel.isPrimaryButtonDisabled)
  }

  func testDidPairWallet_withZeroPairedWallets_keepsButtonDisabled() async {
    setupStatusResponse(state: .inTargetWalletPairing, pairedWalletCount: 0, limitReached: false)

    viewModel.didPairWallet()

    await waitForAsyncTask()

    XCTAssertFalse(viewModel.isBackButtonHidden)
    XCTAssertEqual(viewModel.pairedDevicesCounter, -1) // -1 because the requestCase contains a deferred credential
    XCTAssertFalse(viewModel.isLimitReached)
    XCTAssertTrue(viewModel.isPrimaryButtonDisabled)
  }

  func testDidPairWallet_withOnePairedWallet_enablesButton() async {
    setupStatusResponse(state: .inTargetWalletPairing, pairedWalletCount: 1, limitReached: false)

    viewModel.didPairWallet()

    await waitForAsyncTask()

    XCTAssertTrue(viewModel.isBackButtonHidden)
    XCTAssertEqual(viewModel.pairedDevicesCounter, 0)
    XCTAssertFalse(viewModel.isLimitReached)
    XCTAssertFalse(viewModel.isPrimaryButtonDisabled)
  }

  func testDidPairWallet_withOnePairedWalletAndNoDeferredCredential_enablesButton() async {
    fetchEIDRequestCaseUseCase.executeCaseIdReturnValue = EIDRequestCase.Mock.sampleAgentReview
    setupStatusResponse(state: .inTargetWalletPairing, pairedWalletCount: 1, limitReached: false)

    viewModel.didPairWallet()

    await waitForAsyncTask()

    XCTAssertTrue(viewModel.isBackButtonHidden)
    XCTAssertEqual(viewModel.pairedDevicesCounter, 1)
    XCTAssertFalse(viewModel.isLimitReached)
    XCTAssertFalse(viewModel.isPrimaryButtonDisabled)
  }

  // MARK: - Computed Properties Tests

  func testIsPrimaryButtonDisabled_withNoTargetWallets() {
    viewModel.targetWallets = nil
    XCTAssertTrue(viewModel.isPrimaryButtonDisabled)
  }

  func testIsPrimaryButtonDisabled_withEmptyPairedWallets() {
    viewModel.targetWallets = EIDRequestStatus.TargetWallet(limitReached: false, pairedWallets: [])
    XCTAssertTrue(viewModel.isPrimaryButtonDisabled)
  }

  func testIsPrimaryButtonDisabled_withPairedWallets() {
    viewModel.targetWallets = EIDRequestStatus.TargetWallet(
      limitReached: false,
      pairedWallets: [.init(pairedAt: Date(), walletPairingId: mockWalletPairingId)])
    XCTAssertFalse(viewModel.isPrimaryButtonDisabled)
  }

  func testIsBackButtonHidden_whenButtonDisabled() {
    viewModel.targetWallets = nil
    XCTAssertFalse(viewModel.isBackButtonHidden)
  }

  func testIsBackButtonHidden_whenButtonEnabled() {
    viewModel.targetWallets = EIDRequestStatus.TargetWallet(
      limitReached: false,
      pairedWallets: [.init(pairedAt: Date(), walletPairingId: mockWalletPairingId)])
    XCTAssertTrue(viewModel.isBackButtonHidden)
  }

  func testPairedDevicesCounter_withNoRequestCase() {
    viewModel.targetWallets = EIDRequestStatus.TargetWallet(
      limitReached: false,
      pairedWallets: [.init(pairedAt: Date(), walletPairingId: mockWalletPairingId)])
    XCTAssertEqual(viewModel.pairedDevicesCounter, 0)
  }

  func testIsCurrentDevicePaired_withDeferredCredential() async {
    setupSuccessfulStatusResponse()
    await viewModel.fetchStatus()

    XCTAssertTrue(viewModel.isCurrentDevicePaired)
  }

  func testIsCurrentDevicePaired_withoutDeferredCredential() async {
    fetchEIDRequestCaseUseCase.executeCaseIdReturnValue = EIDRequestCase.Mock.sampleAgentReview
    setupSuccessfulStatusResponse()
    await viewModel.fetchStatus()

    XCTAssertFalse(viewModel.isCurrentDevicePaired)
  }

  func testCurrentDevicePairingDate_withDeferredCredential_returnsFormattedDate() async {
    setupSuccessfulStatusResponse()
    await viewModel.fetchStatus()

    XCTAssertNotNil(viewModel.currentDevicePairingDate)
  }

  func testCurrentDevicePairingDate_withoutDeferredCredential_returnsNil() async {
    fetchEIDRequestCaseUseCase.executeCaseIdReturnValue = EIDRequestCase.Mock.sampleAgentReview
    setupSuccessfulStatusResponse()
    await viewModel.fetchStatus()

    XCTAssertNil(viewModel.currentDevicePairingDate)
  }

  func testIsLimitReached_withNoTargetWallets() {
    viewModel.targetWallets = nil
    XCTAssertFalse(viewModel.isLimitReached)
  }

  func testIsLimitReached_whenLimitNotReached() {
    viewModel.targetWallets = EIDRequestStatus.TargetWallet(limitReached: false, pairedWallets: [])
    XCTAssertFalse(viewModel.isLimitReached)
  }

  func testIsLimitReached_whenLimitReached() {
    viewModel.targetWallets = EIDRequestStatus.TargetWallet(limitReached: true, pairedWallets: [])
    XCTAssertTrue(viewModel.isLimitReached)
  }

  func testShouldShowCurrentDeviceSection_whenLimitReachedAndCurrentDeviceNotPaired_isFalse() {
    fetchEIDRequestCaseUseCase.executeCaseIdReturnValue = EIDRequestCase.Mock.sampleAgentReview
    viewModel.targetWallets = EIDRequestStatus.TargetWallet(limitReached: true, pairedWallets: [])

    XCTAssertFalse(viewModel.shouldShowCurrentDeviceSection)
  }

  func testShouldShowCurrentDeviceSection_whenCurrentDeviceCanStillBePaired_isTrue() {
    fetchEIDRequestCaseUseCase.executeCaseIdReturnValue = EIDRequestCase.Mock.sampleAgentReview
    viewModel.targetWallets = EIDRequestStatus.TargetWallet(limitReached: false, pairedWallets: [])

    XCTAssertTrue(viewModel.shouldShowCurrentDeviceSection)
  }

  func testShouldShowCurrentDeviceSection_whenCurrentDeviceIsPaired_isTrue() async {
    setupSuccessfulStatusResponse()

    await viewModel.fetchStatus()

    XCTAssertTrue(viewModel.shouldShowCurrentDeviceSection)
  }

  func testShouldShowCurrentDeviceSection_whenCurrentDevicePairingFinishedInSession_isTrue() {
    let pairingDate = "18.03.2026 14:15"
    viewModel.currentDevicePairingState = .paired(pairingDate)
    viewModel.targetWallets = EIDRequestStatus.TargetWallet(limitReached: true, pairedWallets: [])

    XCTAssertTrue(viewModel.shouldShowCurrentDeviceSection)
  }

  // MARK: - Polling Delegate Tests

  func testPollingManagerDidUpdateState_acceptedState_updateCurrentDevice() {
    setupSuccessfulStatusResponse()
    viewModel.currentDevicePairingState = .loading

    let pollingState = WalletPairingPollingManager.State.state(.accepted)

    viewModel.pollingManager(walletPairingPollingManager, didUpdateState: pollingState)

    XCTAssertEqual(walletPairingPollingManager.stopPollingCallsCount, 1)
    XCTAssertEqual(viewModel.toast?.message, L10n.tkEidRequestWalletPairingNotificationSuccess)
    XCTAssertTrue(accessibilityFeedback.stopAnnouncingCalled)

    // Verify paired state with formatted date
    if case .paired(let dateString) = viewModel.currentDevicePairingState {
      XCTAssertFalse(dateString.isEmpty)
      XCTAssertEqual(dateString, walletPairingDateFormatter.string(from: Date()))
    } else {
      XCTFail("Expected .paired state")
    }
  }

  func testPollingManagerDidUpdateState_rejectedState_stopsCurrentDevicePairing() {
    let pollingState = WalletPairingPollingManager.State.state(.rejected)

    viewModel.pollingManager(walletPairingPollingManager, didUpdateState: pollingState)

    XCTAssertEqual(viewModel.currentDevicePairingState, .initial)
    XCTAssertEqual(walletPairingPollingManager.stopPollingCallsCount, 1)
  }

  func testPollingManagerDidUpdateState_openState_noAction() {
    let pollingState = WalletPairingPollingManager.State.state(.open)

    viewModel.pollingManager(walletPairingPollingManager, didUpdateState: pollingState)

    XCTAssertEqual(viewModel.currentDevicePairingState, .initial)
    XCTAssertFalse(walletPairingPollingManager.stopPollingCalled)
  }

  func testPollingManagerDidUpdateState_errorState_stopsPolling() {
    let errorState = WalletPairingPollingManager.State.error("Poke")

    viewModel.pollingManager(walletPairingPollingManager, didUpdateState: errorState)

    XCTAssertTrue(walletPairingPollingManager.stopPollingCalled)
  }

  // MARK: - Animation Tests

  func testHandleStatus_usesAnimation() async {
    setupSuccessfulStatusResponse()

    // Initial state
    XCTAssertEqual(viewModel.pairedDevicesCounter, 0)
    XCTAssertFalse(viewModel.isLimitReached)

    viewModel.didPairWallet()

    await waitForAsyncTask()

    XCTAssertEqual(viewModel.pairedDevicesCounter, 1)
    XCTAssertTrue(viewModel.isLimitReached)
  }

  // MARK: - Integration Tests

  func testFullPairingFlow_currentDevice() async {
    setupSuccessfulStatusResponse()

    // Start pairing
    await viewModel.pairDevice(.current)

    // Verify polling started
    XCTAssertTrue(walletPairingPollingManager.startPollingForPairingIdCalled)

    // Simulate accepted state
    viewModel.pollingManager(
      walletPairingPollingManager,
      didUpdateState: .state(.accepted))

    // Verify toast shown
    XCTAssertEqual(viewModel.toast?.message, L10n.tkEidRequestWalletPairingNotificationSuccess)

    // Verify paired state
    if case .paired = viewModel.currentDevicePairingState {
      XCTAssert(true)
    } else {
      XCTFail("Expected paired state")
    }

    await waitForAsyncTask()

    // Verify status updated
    XCTAssertNotNil(viewModel.targetWallets)
  }

  func testFullPairingFlow_otherDevice() async {
    // Navigate to pairing offer
    await viewModel.pairDevice(.other)

    if case .walletPairingOffer = viewModel.destination {
      XCTAssert(true)
    } else {
      XCTFail("Expected walletPairingOffer destination")
    }

    // Simulate successful pairing
    setupSuccessfulStatusResponse()
    viewModel.didPairWallet()

    await waitForAsyncTask()

    // Verify UI updated
    XCTAssertFalse(viewModel.isPrimaryButtonDisabled)
    XCTAssertTrue(viewModel.isBackButtonHidden)
  }

  // MARK: Private

  private let mockCaseId = "testCaseId"
  private let mockPairingId = "testPairingId"
  private let mockDeviceModel = "iPhone 16"
  private let mockWalletPairingId = "walletPairingId"

  private var context: EIDRequestContext!
  private var viewModel: WalletPairingListViewModel!
  private var accessibilityFeedback: WalletPairingAccessibilityFeedbackProtocolSpy!
  private var fetchEIDRequestStatusUseCase: FetchEIDRequestStatusUseCaseProtocolSpy!
  private var fetchEIDRequestCaseUseCase: FetchEIDRequestCaseUseCaseProtocolSpy!
  private var pairWalletUseCase: PairWalletUseCaseProtocolSpy!
  private var saveWalletPairingIdUseCase: SaveWalletPairingIdUseCaseProtocolSpy!
  private var walletPairingDateFormatter: DateFormatter!
  private var walletPairingPollingManager: WalletPairingPollingProtocolSpy!

  private func registerMocks() {

    let fetchEIDRequestStatusUseCase = FetchEIDRequestStatusUseCaseProtocolSpy()
    self.fetchEIDRequestStatusUseCase = fetchEIDRequestStatusUseCase
    let fetchEIDRequestCaseUseCase = FetchEIDRequestCaseUseCaseProtocolSpy()
    self.fetchEIDRequestCaseUseCase = fetchEIDRequestCaseUseCase
    fetchEIDRequestCaseUseCase.executeCaseIdReturnValue = EIDRequestCase(
      id: "id",
      rawMRZ: [],
      documentNumber: "documentNumber",
      lastName: "lastname",
      firstName: "firstname",
      deferredCredential: DeferredCredential.Mock.sample)

    Container.shared.fetchEIDRequestCaseUseCase.register { fetchEIDRequestCaseUseCase }
    Container.shared.fetchEIDRequestStatusUseCase.register { fetchEIDRequestStatusUseCase }

    let context = EIDRequestContext()
    self.context = context
    context.caseId = mockCaseId

    let pairWalletUseCase = PairWalletUseCaseProtocolSpy()
    self.pairWalletUseCase = pairWalletUseCase
    pairWalletUseCase.executeForReturnValue = mockPairingId
    let saveWalletPairingIdUseCase = SaveWalletPairingIdUseCaseProtocolSpy()
    self.saveWalletPairingIdUseCase = saveWalletPairingIdUseCase

    let walletPairingDateFormatter = DateFormatter(format: "dd.MM.yyyy HH:mm")
    self.walletPairingDateFormatter = walletPairingDateFormatter
    let walletPairingPollingManager = WalletPairingPollingProtocolSpy()
    self.walletPairingPollingManager = walletPairingPollingManager

    let accessibilityFeedback = WalletPairingAccessibilityFeedbackProtocolSpy()
    self.accessibilityFeedback = accessibilityFeedback

    let deviceInfoProvider = DeviceInfoProviderProtocolSpy()
    deviceInfoProvider.modelDescription = mockDeviceModel

    Container.shared.deviceInfoProvider.register { deviceInfoProvider }
    Container.shared.pairWalletUseCase.register { pairWalletUseCase }
    Container.shared.saveWalletPairingIdUseCase.register { saveWalletPairingIdUseCase }
    Container.shared.walletPairingAccessibilityFeedback.register { accessibilityFeedback }
    Container.shared.walletPairingDateFormatter.register { walletPairingDateFormatter }
    Container.shared.walletPairingPollingManager.register { walletPairingPollingManager }
    Container.shared.eidRequestContext.register { context }
    Container.shared.eidRequestFlowCoordinator.register { EIDRequestFlowCoordinatorProtocolSpy() }
  }

  private func setupSuccessfulStatusResponse() {
    setupStatusResponse(state: .inTargetWalletPairing, pairedWalletCount: 2, limitReached: true)
  }

  private func setupStatusResponse(state: EIDRequestStatus.State, pairedWalletCount: Int = 0, limitReached: Bool = false) {
    var pairedWallets = [EIDRequestStatus.TargetWallet.PairedWallet]()
    for _ in 0..<pairedWalletCount {
      pairedWallets.append(.init(pairedAt: Date(), walletPairingId: "walletPairingId"))
    }
    let targetWallets = EIDRequestStatus.TargetWallet(limitReached: limitReached, pairedWallets: pairedWallets)

    let status = EIDRequestStatus(state: state, onlineSessionStartCloseAt: nil, queueInformation: nil, legalRepresentant: nil, targetWallets: targetWallets)
    fetchEIDRequestStatusUseCase.executeForReturnValue = status
  }

  private func waitForAsyncTask() async {
    // Wait for the async task in didPairWallet to complete
    await withCheckedContinuation { continuation in
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
        continuation.resume()
      }
    }
  }
}
