import BITAnalytics
import BITCore
import BITL10n
import FactoryKit
import NavigatorUI
import XCTest
@testable import BITAVWrapper
@testable import BITEIDRequest
@testable import BITEIDRequestShared
@testable import BITTestingCore
@testable import BITTheming

// MARK: - NFCScanViewModelTests

// swiftlint:disable implicitly_unwrapped_optional force_unwrapping

@MainActor
class NFCScanViewModelTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()
    Container.shared.reset()
    registerMocks()
    createSuccessCase()
    viewModel = NFCScanViewModel()
  }

  override func tearDown() async throws {
    Container.shared.reset()
    try await super.tearDown()
  }

  func testInitialState_destinationIsNil() {
    XCTAssertNil(avBeam.messageDelegate)
    XCTAssertNil(avBeam.nfcDelegate)
    XCTAssertNil(viewModel.destination)
  }

  func testStartNFCScan_registersDelegates() async {
    await viewModel.startNFCScan()

    XCTAssertTrue(avBeam.messageDelegate === viewModel)
    XCTAssertTrue(avBeam.nfcDelegate === viewModel)
  }

  func testStartNFCScan_afterOnDisappear_registersDelegatesAgain() async {
    await viewModel.startNFCScan()
    viewModel.onDisappear()

    await viewModel.startNFCScan()

    XCTAssertTrue(avBeam.messageDelegate === viewModel)
    XCTAssertTrue(avBeam.nfcDelegate === viewModel)
  }

  func testOnDisappear_removesDelegates() async {
    await viewModel.startNFCScan()

    viewModel.onDisappear()

    XCTAssertNil(avBeam.messageDelegate)
    XCTAssertNil(avBeam.nfcDelegate)
  }

  func testIdentityType_contextWithoutIdentityType_isPassport() {
    mockContext.identityType = nil

    XCTAssertEqual(viewModel.identityType, .passport)
  }

  func testIdentityType_contextWithIdentityType_isContextIdentityType() {
    mockContext.identityType = .foreignerPermit

    XCTAssertEqual(viewModel.identityType, .foreignerPermit)
  }

  func testTitle_passport_isPassportTitle() {
    mockContext.identityType = .passport

    XCTAssertEqual(viewModel.title, L10n.eidRequestNfcScanPassportTitle)
  }

  func testTitle_identityCard_isSwissIdTitle() {
    mockContext.identityType = .identityCard

    XCTAssertEqual(viewModel.title, L10n.eidRequestNfcScanSwissIdTitle)
  }

  func testTitle_foreignerPermit_isResidentPermitTitle() {
    mockContext.identityType = .foreignerPermit

    XCTAssertEqual(viewModel.title, L10n.eidRequestNfcScanResidentPermitTitle)
  }

  func testStartNFCScan_success() async {
    await viewModel.startNFCScan()

    XCTAssertEqual(avBeam.startNfcScanConfigCallsCount, 1)
    XCTAssertEqual(avBeam.startNfcScanConfigReceivedConfig, mockNfcConfiguration)

    XCTAssertEqual(avBeamNFCConfigurator.configureForAuthenticationTokenCallsCount, 1)
    XCTAssertEqual(avBeamNFCConfigurator.configureForAuthenticationTokenReceivedArguments?.authenticationToken, mockAutoVerificationResponse.jwt)
    XCTAssertEqual(avBeamNFCConfigurator.configureForAuthenticationTokenReceivedArguments?.caseId, mockCaseId)
  }

  func testStartNFCScan_fetchesRequestStatus() async {
    await viewModel.startNFCScan()

    XCTAssertEqual(fetchEIDRequestStatusUseCase.executeForCallsCount, 1)
    XCTAssertEqual(fetchEIDRequestStatusUseCase.executeForReceivedCaseId, mockCaseId)
  }

  func testStartNFCScan_stateNotAutoVerification_routeToTimeout() async {
    fetchEIDRequestStatusUseCase.executeForReturnValue = .Mock.createSample(state: .expired)

    await viewModel.startNFCScan()

    XCTAssertEqual(viewModel.destination, .timeout)
    XCTAssertFalse(avBeamNFCConfigurator.configureForAuthenticationTokenCalled)
    XCTAssertFalse(avBeam.startNfcScanConfigCalled)
  }

  func testStartNFCScan_fetchStatusFails_routeToError() async {
    fetchEIDRequestStatusUseCase.executeForThrowableError = TestingError.error

    await viewModel.startNFCScan()

    guard case .error(.retry) = viewModel.destination else {
      return XCTFail("viewModel.destination should be .error(.retry)")
    }
    XCTAssertFalse(avBeamNFCConfigurator.configureForAuthenticationTokenCalled)
    XCTAssertFalse(avBeam.startNfcScanConfigCalled)
  }

  func testStartNFCScan_moduleNotInitialized_routeToError() async {
    avBeam.startNfcScanConfigThrowableError = AVBeamError.moduleNotInitialized

    await viewModel.startNFCScan()

    if case .error = viewModel.destination {
      XCTAssertTrue(true)
    } else {
      XCTFail("viewModel.destination should be .error")
    }
  }

  func testStartNFCScan_missingCaseId_routeToError() async {
    mockContext.caseId = nil

    await viewModel.startNFCScan()

    if case .error = viewModel.destination {
      XCTAssertTrue(true)
    } else {
      XCTFail("viewModel.destination should be .error")
    }
  }

  func testStartNFCScan_missingAuhtenticationToken_routeToError() async {
    mockContext.autoVerificationResponse = nil

    await viewModel.startNFCScan()

    if case .error = viewModel.destination {
      XCTAssertTrue(true)
    } else {
      XCTFail("viewModel.destination should be .error")
    }
  }

  func testStartNFCScan_fetchConfigurationFails_throwsError() async {
    avBeamNFCConfigurator.configureForAuthenticationTokenThrowableError = TestingError.error

    await viewModel.startNFCScan()

    if case .error = viewModel.destination {
      XCTAssertTrue(true)
    } else {
      XCTFail("viewModel.destination should be .error")
    }
  }

  func testDidCompleteNfcScan_successfully_routeToNfcResult() async {
    viewModel.didCompleteNfcScan(packageResult: .Mock.sample)

    try? await Task.sleep(nanoseconds: 100_000)

    XCTAssertEqual(viewModel.destination, .nfcScanResult(mockPackageResult))
  }

  func testDidCompleteNfcScan_nfcError_routeToError() async {
    let mockContext = EIDRequestContext.Mock.scanDocumentSample
    self.mockContext = mockContext

    Container.shared.eidRequestContext.register { mockContext }
    viewModel = NFCScanViewModel()

    let error = AVBeamError.nfcTechnicalError

    viewModel.didCompleteNfcScan(packageResult: .Mock.with(nfcError: error))

    try? await Task.sleep(nanoseconds: 100_000)

    XCTAssertEqual(viewModel.destination, .error(.nfcScanFailed(AppErrorEvent(from: error), { _ in })))
  }

  func testDidCompleteNfcScan_nfcTimeout_doesNothing() async {
    viewModel.didCompleteNfcScan(packageResult: .Mock.with(nfcError: .nfcSessionInvalidated))

    try? await Task.sleep(nanoseconds: 100_000)

    XCTAssertNil(viewModel.destination)
  }

  func testDidCompleteNfcScan_avError_routeToError() async {
    let mockContext = EIDRequestContext.Mock.scanDocumentSample
    self.mockContext = mockContext

    Container.shared.eidRequestContext.register { mockContext }
    viewModel = NFCScanViewModel()

    let error = AVBeamError.faceCaptureGeneric

    viewModel.didCompleteNfcScan(packageResult: .Mock.with(errorCode: error))

    try? await Task.sleep(nanoseconds: 100_000)

    XCTAssertEqual(viewModel.destination, .error(.nfcScanFailed(AppErrorEvent(from: error), { _ in })))
  }

  func testDidCompleteNfcScan_thirdFailure_routeToRetryOrClose() async {
    let error = AVBeamError.nfcTechnicalError

    await failNFCScan(times: 3, with: error)

    XCTAssertEqual(viewModel.destination, .error(.nfcScanAttemptsExhausted(AppErrorEvent(from: error), { _ in })))
  }

  func testDidCompleteNfcScan_failureBeforeMaxAttempts_doesNotLogAttemptsExhausted() async {
    await failNFCScan(times: 2, with: .nfcTechnicalError)

    XCTAssertFalse(loggedErrors.contains(.nfcScanAttemptsExhausted))
  }

  func testDidCompleteNfcScan_thirdFailure_logsAttemptsExhausted() async {
    await failNFCScan(times: 3, with: .nfcTechnicalError)

    XCTAssertEqual(loggedErrors.filter { $0 == .nfcScanAttemptsExhausted }.count, 1)
  }

  func testDidCompleteNfcScan_failureAfterMaxAttempts_keepsRetryOrClose() async {
    await failNFCScan(times: 4, with: .nfcTechnicalError)

    XCTAssertEqual(viewModel.destination, .error(.nfcScanAttemptsExhausted(AppErrorEvent(from: AVBeamError.nfcTechnicalError), { _ in })))
    XCTAssertEqual(loggedErrors.filter { $0 == .nfcScanAttemptsExhausted }.count, 1)
  }

  func testDidCompleteNfcScan_successAfterFailures_resetsFailedAttempts() async {
    let error = AVBeamError.nfcTechnicalError

    await failNFCScan(times: 2, with: error)
    viewModel.didCompleteNfcScan(packageResult: .Mock.sample)
    await failNFCScan(times: 2, with: error)

    XCTAssertEqual(viewModel.destination, .error(.nfcScanFailed(AppErrorEvent(from: error), { _ in })))
    XCTAssertFalse(loggedErrors.contains(.nfcScanAttemptsExhausted))
  }

  func testDidCompleteNfcScan_retryOrCloseShown_releasesViewModel() async {
    viewModel = nil

    let releasedViewModel = await releasedViewModelAfterFailing(times: 3, with: .nfcTechnicalError)

    XCTAssertNil(releasedViewModel)
  }

  func testDidCompleteNfcScan_criticalErrorShown_releasesViewModel() async {
    viewModel = nil

    let releasedViewModel = await releasedViewModelAfterFailing(times: 1, with: .nfcNotSupported)

    XCTAssertNil(releasedViewModel)
  }

  // MARK: Private

  private var viewModel: NFCScanViewModel!

  private let mockCaseId = "caseId"
  private let mockAutoVerificationResponse = AutoVerificationResponse.Mock.nfcSample
  private let mockPackageResult = AVBeamPackageResult.Mock.sample
  private let mockNfcConfiguration = AVBeamScanNfcConfig.Mock.sample
  private var mockContext: EIDRequestContext!

  private var avBeam: AVBeamProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!
  private var avBeamNFCConfigurator: AVBeamNFCConfiguratorProtocolSpy!
  private var fetchEIDRequestStatusUseCase: FetchEIDRequestStatusUseCaseProtocolSpy!

  private var loggedErrors: [EIDRequestError] {
    analytics.logErrorEventReceivedInvocations.compactMap { ($0 as? AppErrorEvent)?.error() as? EIDRequestError }
  }

  private func registerMocks() {
    let analytics = AnalyticsProtocolSpy()
    self.analytics = analytics
    Container.shared.analytics.register { analytics }
    let avBeamNFCConfigurator = AVBeamNFCConfiguratorProtocolSpy()
    self.avBeamNFCConfigurator = avBeamNFCConfigurator
    let avBeam = AVBeamProtocolSpy()
    self.avBeam = avBeam
    let fetchEIDRequestStatusUseCase = FetchEIDRequestStatusUseCaseProtocolSpy()
    self.fetchEIDRequestStatusUseCase = fetchEIDRequestStatusUseCase

    let mockContext = EIDRequestContext(caseId: mockCaseId, autoVerificationResponse: mockAutoVerificationResponse)
    self.mockContext = mockContext

    Container.shared.eidRequestContext.register { mockContext }
    Container.shared.avBeam.register { avBeam }
    Container.shared.avBeamNFCConfigurator.register { avBeamNFCConfigurator }
    Container.shared.fetchEIDRequestStatusUseCase.register { fetchEIDRequestStatusUseCase }
    Container.shared.maxFailedNFCScanAttempts.register { 3 }
    Container.shared.eidRequestFlowCoordinator.register { EIDRequestFlowCoordinatorProtocolSpy() }
  }

  private func failNFCScan(times: Int, with error: AVBeamError) async {
    for _ in 0..<times {
      viewModel.didCompleteNfcScan(packageResult: .Mock.with(nfcError: error))
    }
    try? await Task.sleep(nanoseconds: 100_000)
  }

  private func releasedViewModelAfterFailing(times: Int, with error: AVBeamError) async -> NFCScanViewModel? {
    weak var weakViewModel: NFCScanViewModel?
    var errorShown = false

    do {
      let viewModel = NFCScanViewModel()
      weakViewModel = viewModel
      for _ in 0..<times {
        viewModel.didCompleteNfcScan(packageResult: .Mock.with(nfcError: error))
      }
      try? await Task.sleep(nanoseconds: 100_000)
      if case .error = viewModel.destination { errorShown = true }
    }

    XCTAssertTrue(errorShown)
    return weakViewModel
  }

  private func createSuccessCase() {
    avBeamNFCConfigurator.configureForAuthenticationTokenReturnValue = mockNfcConfiguration
    fetchEIDRequestStatusUseCase.executeForReturnValue = .Mock.sampleAutoVerification
  }
}
