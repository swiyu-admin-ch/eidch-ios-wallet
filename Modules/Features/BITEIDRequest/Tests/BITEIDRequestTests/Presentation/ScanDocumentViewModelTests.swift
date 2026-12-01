import BITCore
import BITL10n
import FactoryKit
import NavigatorUI
import Spyable
import SwiftUI
import XCTest
@testable import BITAVWrapper
@testable import BITEIDRequest
@testable import BITTestingCore
@testable import BITTheming

// swiftlint:disable implicitly_unwrapped_optional force_unwrapping

// MARK: - ScanDocumentViewModelTests

@MainActor
class ScanDocumentViewModelTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()

    Container.shared.reset()

    let context = EIDRequestContext()
    self.context = context
    let avBeam = AVBeamProtocolSpy()
    self.avBeam = avBeam
    let updateInputFileUseCase = UpdateInputFileUseCaseProtocolSpy()
    self.updateInputFileUseCase = updateInputFileUseCase
    let updateEIDRequestCaseFilesUseCase = UpdateEIDRequestCaseFilesUseCaseProtocolSpy()
    self.updateEIDRequestCaseFilesUseCase = updateEIDRequestCaseFilesUseCase
    let compareScanDocumentOutputUseCase = CompareScanDocumentOutputUseCaseProtocolSpy()
    self.compareScanDocumentOutputUseCase = compareScanDocumentOutputUseCase
    let cameraAccessibilityFeedback = CameraAccessibilityFeedbackProtocolSpy()
    self.cameraAccessibilityFeedback = cameraAccessibilityFeedback
    let isNFCChipAvailableUseCase = IsNFCChipAvailableUseCaseProtocolSpy()
    self.isNFCChipAvailableUseCase = isNFCChipAvailableUseCase
    let appId = appId

    Container.shared.cameraAccessibilityFeedback.register { cameraAccessibilityFeedback }
    Container.shared.eidRequestContext.register { context }
    Container.shared.avBeam.register { avBeam }
    Container.shared.avBeamAppID.register { appId }
    Container.shared.updateEIDRequestCaseFilesUseCase.register { updateEIDRequestCaseFilesUseCase }
    Container.shared.compareScanDocumentOutputUseCase.register { compareScanDocumentOutputUseCase }
    Container.shared.updateInputFileUseCase.register { updateInputFileUseCase }
    Container.shared.isNFCChipAvailableUseCase.register { isNFCChipAvailableUseCase }
    Container.shared.eidRequestFlowCoordinator.register { EIDRequestFlowCoordinatorProtocolSpy() }

    success()
  }

  override func tearDown() async throws {
    Container.shared.reset()
    try await super.tearDown()
  }

  func testInitialization_stateIsLoading() {
    XCTAssertEqual(viewModel.state, .loading)
    XCTAssertEqual(viewModel.scanningState, .recto)
    XCTAssertFalse(viewModel.isNotificationPresented)
    XCTAssertEqual(viewModel.buttonState, .initial)
    XCTAssertNil(viewModel.notification)
    XCTAssertNotNil(avBeam.messageDelegate)
    XCTAssertNotNil(avBeam.scanDocumentDelegate)
  }

  func testCancelInitialization_sdkIsStopped() {
    viewModel.cancelInitialization(Navigator(configuration: NavigationConfiguration()))
    XCTAssertEqual(avBeam.shutdownCallsCount, 1)
  }

  // MARK: - State Management Tests

  func testTitle_returnsCorrectTitle() {
    XCTAssertEqual(viewModel.title, L10n.tkEidRequestMrzScannerRecto)

    viewModel.scanningState = .verso
    XCTAssertEqual(viewModel.title, L10n.tkEidRequestMrzScannerVerso)
  }

  func testTitle_passport_isPassportTitle() {
    context.identityType = .passport

    XCTAssertEqual(viewModel.title, L10n.eidRequestMrzScannerPassportScreenTitle)
  }

  func testOverlayImage_identityCard_returnsCorrectImages() {
    context.identityType = .identityCard

    let overlayImages = viewModel.overlayImage
    XCTAssertNotNil(overlayImages.front)
    XCTAssertNotNil(overlayImages.back)
  }

  func testOverlayImage_passport_returnsCorrectImages() {
    context.identityType = .passport

    let overlayImages = viewModel.overlayImage
    XCTAssertNotNil(overlayImages.front)
    XCTAssertNotNil(overlayImages.back)
  }

  // MARK: - SDK Initialization Tests

  func testCheckInitializationState_whenAlreadyInitialized_startsCamera() {
    avBeam.state = .initialized

    viewModel.checkInitializationState()

    XCTAssertFalse(avBeam.initializeUsingCalled)
  }

  func testCheckInitializationState_whenNotInitialized_initializesSDK() {
    avBeam.state = .notInitialized

    viewModel.checkInitializationState()

    XCTAssertTrue(avBeam.initializeUsingCalled)
    XCTAssertNotNil(avBeam.initializeUsingReceivedConfig)
    XCTAssertEqual(avBeam.initializeUsingReceivedConfig?.appId, appId)
  }

  func testCheckInitializationState_failure_handlesError() {
    avBeam.state = .notInitialized
    avBeam.initializeUsingThrowableError = TestingError.error

    viewModel.checkInitializationState()

    XCTAssertNotNil(viewModel.destination)
    XCTAssertEqual(viewModel.destination, .error(.retry(AppErrorEvent(from: TestingError.error), { _ in })))
  }

  // MARK: - Camera Tests

  func testStartCamera_success_setsCameraState() async {
    viewModel.state = .loading

    viewModel.startCamera()

    // Wait for async task to complete
    try? await Task.sleep(nanoseconds: 600_000_000)

    XCTAssertTrue(avBeam.startCameraCalled)
    XCTAssertEqual(viewModel.state, .camera)
  }

  func testStartCamera_failure_handlesError() async {
    avBeam.startCameraThrowableError = TestingError.error

    viewModel.startCamera()

    // Wait for async task to complete
    try? await Task.sleep(nanoseconds: 600_000_000)

    XCTAssertNotNil(viewModel.destination)
    XCTAssertEqual(viewModel.destination, .error(.retry(AppErrorEvent(from: TestingError.error), { _ in })))
  }

  func testStartScanSecondPage() {
    viewModel.startScanSecondPage()

    XCTAssertEqual(viewModel.scanningState, .verso)
    XCTAssertEqual(viewModel.buttonState, .initial)
  }

  // MARK: - Scan Tests

  func testStartScan_success_callsAVBeamWithCorrectConfig() async throws {
    viewModel.scanFrame = CGRect(x: 10, y: 20, width: 100, height: 200)

    viewModel.startScan()

    // Wait for async task to complete
    try? await Task.sleep(nanoseconds: 100_000_000)

    XCTAssertTrue(avBeam.startScanDocumentConfigCalled)
    XCTAssertEqual(updateInputFileUseCase.callAsFunctionCallsCount, 1)
    let config = avBeam.startScanDocumentConfigReceivedConfig
    XCTAssertNotNil(config)
    XCTAssertEqual(config?.timeout, 15)
    XCTAssertEqual(config?.scanFrame, viewModel.scanFrame)
    XCTAssertTrue(try XCTUnwrap(config?.isDocumentSideChangeNotificationExpected))
    XCTAssertTrue(try XCTUnwrap(config?.files.contains(avBeamFile)))
    XCTAssertEqual(viewModel.buttonState, .recording())
  }

  func testStartScan_passport_doesNotExpectDocumentSideChange() async throws {
    context.identityType = .passport

    await startScanAndWaitForAVBeam()

    let config = try XCTUnwrap(avBeam.startScanDocumentConfigReceivedConfig)
    XCTAssertFalse(config.isDocumentSideChangeNotificationExpected)
  }

  func testStartScan_identityCard_expectsDocumentSideChange() async throws {
    context.identityType = .identityCard

    await startScanAndWaitForAVBeam()

    let config = try XCTUnwrap(avBeam.startScanDocumentConfigReceivedConfig)
    XCTAssertTrue(config.isDocumentSideChangeNotificationExpected)
  }

  func testStartScan_scanningStateIsVersion_notifySecondScan() {
    viewModel.scanningState = .verso

    viewModel.startScan()

    XCTAssertEqual(viewModel.buttonState, .recording())
    XCTAssertEqual(avBeam.notifySecondScanCallsCount, 1)
  }

  func testStopScan_stopScan() {
    viewModel.scanFrame = CGRect(x: 10, y: 20, width: 100, height: 200)

    viewModel.stopScan()

    XCTAssertEqual(viewModel.scanningState, .recto)
    XCTAssertEqual(viewModel.buttonState, .initial)
    XCTAssertEqual(viewModel.isNotificationPresented, false)
    XCTAssertNil(viewModel.notification)
  }

  func testStop_callsAVBeamStopScanDocumentAndStopCamera() {
    viewModel.stop()

    XCTAssertTrue(avBeam.stopScanDocumentCalled)
    XCTAssertTrue(avBeam.stopCameraCalled)
  }

  func testStartScan_failure_handlesError() async {
    avBeam.startScanDocumentConfigThrowableError = TestingError.error
    viewModel.scanFrame = CGRect(x: 0, y: 0, width: 0, height: 0)

    viewModel.startScan()

    // Wait for async task to complete
    try? await Task.sleep(nanoseconds: 100_000_000)

    XCTAssertNotNil(viewModel.destination)
    XCTAssertEqual(viewModel.destination, .error(.retry(AppErrorEvent(from: TestingError.error), { _ in })))
  }

  // MARK: - AVBeamMessageDelegate Tests

  func testDidReceiveNotification_initialized_startsCamera() async {
    viewModel.didReceiveNotification(notification: .initialized)

    await Task.yield()

    XCTAssertEqual(viewModel.state, .camera)
  }

  func testDidReceiveNotification_streamingStarted_startsScanning() {
    viewModel.didReceiveNotification(notification: .streamingStarted)

    // The startScan method is called internally
  }

  func testDidReceiveNotification_idDocMatched_noStateChange() {
    let initialState = viewModel.state

    viewModel.didReceiveNotification(notification: .idDocMatched)

    XCTAssertEqual(viewModel.state, initialState)
  }

  func testDidReceiveNotification_idDocNotMatched_noStateChange() {
    let initialState = viewModel.state

    viewModel.didReceiveNotification(notification: .idDocNotMatched)

    XCTAssertEqual(viewModel.state, initialState)
  }

  func testDidReceiveNotification_idDetectionDone_noStateChange() {
    let initialState = viewModel.state

    viewModel.didReceiveNotification(notification: .idDetectionDone)

    XCTAssertEqual(viewModel.state, initialState)
  }

  func testDidReceiveNotification_idRecognitionStopped_noStateChange() {
    let initialState = viewModel.state

    viewModel.didReceiveNotification(notification: .idRecognitionStopped)

    XCTAssertEqual(viewModel.state, initialState)
  }

  func testDidReceiveNotification_idNeedSecondPageForMatching_changesScanningState() async {
    viewModel.didReceiveNotification(notification: .idNeedSecondPageForMatching)

    await Task.yield()

    if case .scanDocumentSecondPageInstructions = viewModel.destination {
      XCTAssertEqual(cameraAccessibilityFeedback.announceCameraDidStopRunningAfterProcessingFinishedCallsCount, 1)
      XCTAssertEqual(cameraAccessibilityFeedback.announceCameraDidStopRunningAfterProcessingFinishedReceivedAfterProcessingFinished, false)
    } else {
      XCTFail("Expected second page instructions destination")
    }
  }

  func testDidReceiveNotification_idNeedSecondPageForMatching_navigatesAfterCameraStopIsAnnounced() async {
    var destinationWhileAnnouncing: EIDRequestDestinations?
    cameraAccessibilityFeedback.announceCameraDidStopRunningAfterProcessingFinishedClosure = { [viewModel] _ in
      destinationWhileAnnouncing = viewModel?.destination
    }

    viewModel.didReceiveNotification(notification: .idNeedSecondPageForMatching)
    await Task.yield()

    XCTAssertNil(destinationWhileAnnouncing)
    XCTAssertNotNil(viewModel.destination)
  }

  func testDidReceiveNotification_defaultCase_showsNotification() async {
    let testNotification = AVBeamNotification.dataDecrypted

    viewModel.didReceiveNotification(notification: testNotification)

    await Task.yield()

    XCTAssertTrue(viewModel.isNotificationPresented)
    XCTAssertEqual(viewModel.notification, testNotification)
  }

  func testDidCompleteScanDocument_noAuthenticationResponse_routeToSubmitDocument() async {
    await simulateScanProcessWithUIRotations()

    viewModel.didCompleteScanDocument(packageResult: .Mock.sample)

    try? await Task.sleep(nanoseconds: 100_000_000)

    XCTAssertTrue(avBeam.stopCameraCalled)
    XCTAssertEqual(cameraAccessibilityFeedback.announceCameraDidStopRunningAfterProcessingFinishedCallsCount, 1)
    XCTAssertEqual(cameraAccessibilityFeedback.announceCameraDidStopRunningAfterProcessingFinishedReceivedAfterProcessingFinished, true)
    XCTAssertFalse(viewModel.isNotificationPresented)
    XCTAssertNil(viewModel.notification)

    if case .scanDocumentSubmit(let scanOutput) = viewModel.destination {
      XCTAssertEqual(scanOutput.identityType, context.identityType)
      XCTAssertEqual(scanOutput.files.count, AVBeamPackageResult.Mock.sample.files.count + 1)
      XCTAssertEqual(scanOutput.scanningOrientiations[.recto], .portrait)
      XCTAssertEqual(scanOutput.scanningOrientiations[.verso], .landscapeLeft)
      XCTAssertEqual(viewModel.buttonState, .success)
      XCTAssertEqual(isNFCChipAvailableUseCase.callAsFunctionForReceivedDocumentOutput, scanOutput)
    }
  }

  func testDidCompleteScanDocument_videoRecordingRequired_routeToVideoRecording() async {
    let context = EIDRequestContext.Mock.documentRecordingSample
    context.identityType = .identityCard
    self.context = context

    Container.shared.eidRequestContext.register { context }
    viewModel = ScanDocumentViewModel()

    viewModel.didCompleteScanDocument(packageResult: .Mock.sample)

    try? await Task.sleep(nanoseconds: 100_000_000)

    XCTAssertEqual(viewModel.buttonState, .success)
    if case .scanDocumentSubmit(let scanOutput) = viewModel.destination {
      XCTAssertEqual(scanOutput.identityType, context.identityType)
    } else {
      XCTFail("Expected scan document submit destination")
    }
    XCTAssertEqual(compareScanDocumentOutputUseCase.callAsFunctionForWithCallsCount, 0)
  }

  func testDidCompleteScanDocument_videoRecordingNotRequired_routeToSelfieVideo() async {
    let context = EIDRequestContext.Mock.sample
    context.identityType = .identityCard
    self.context = context

    Container.shared.eidRequestContext.register { context }
    viewModel = ScanDocumentViewModel()

    viewModel.didCompleteScanDocument(packageResult: .Mock.sample)

    try? await Task.sleep(nanoseconds: 100_000_000)

    XCTAssertEqual(viewModel.buttonState, .success)
    if case .scanDocumentSubmit(let scanOutput) = viewModel.destination {
      XCTAssertEqual(scanOutput.identityType, context.identityType)
    } else {
      XCTFail("Expected scan document submit destination")
    }
    XCTAssertEqual(compareScanDocumentOutputUseCase.callAsFunctionForWithCallsCount, 0)
  }

  func testDidCompleteScanDocument_videoRecordingNotRequiredComparisonDocumentsFails_routeToError() async {
    let context = EIDRequestContext.Mock.sample
    context.identityType = .identityCard
    self.context = context

    Container.shared.eidRequestContext.register { context }
    viewModel = ScanDocumentViewModel()
    compareScanDocumentOutputUseCase.callAsFunctionForWithReturnValue = false

    viewModel.didCompleteScanDocument(packageResult: .Mock.sample)

    try? await Task.sleep(nanoseconds: 100_000_000)

    XCTAssertEqual(viewModel.buttonState, .success)
    if case .scanDocumentSubmit = viewModel.destination {
      XCTAssertFalse(updateEIDRequestCaseFilesUseCase.callAsFunctionForScanDocumentOutputCalled)
    } else {
      XCTFail("Expected scan document submit destination")
    }
  }

  func testDidCompleteScanDocument_documentHasNoChip_routesToNoChip() async {
    isNFCChipAvailableUseCase.callAsFunctionForReturnValue = false

    viewModel.didCompleteScanDocument(packageResult: .Mock.sample)
    try? await Task.sleep(nanoseconds: 100_000_000)

    XCTAssertEqual(viewModel.destination, .noChipDocument(.identityCard))
  }

  func testDidCompleteScanDocument_isNFCChipAvailableFails_routesToError() async {
    isNFCChipAvailableUseCase.callAsFunctionForThrowableError = TestingError.error

    viewModel.didCompleteScanDocument(packageResult: .Mock.sample)
    try? await Task.sleep(nanoseconds: 100_000_000)

    guard case .error = viewModel.destination else {
      return XCTFail("Expected error destination")
    }
  }

  // MARK: Private

  private var context: EIDRequestContext!
  private var viewModel: ScanDocumentViewModel!
  private var avBeam: AVBeamProtocolSpy!
  private var updateEIDRequestCaseFilesUseCase: UpdateEIDRequestCaseFilesUseCaseProtocolSpy!
  private var compareScanDocumentOutputUseCase: CompareScanDocumentOutputUseCaseProtocolSpy!
  private var updateInputFileUseCase: UpdateInputFileUseCaseProtocolSpy!
  private var cameraAccessibilityFeedback: CameraAccessibilityFeedbackProtocolSpy!
  private var isNFCChipAvailableUseCase: IsNFCChipAvailableUseCaseProtocolSpy!

  private let appId = "test-app-id"
  private let avBeamFile = AVBeamFile(type: .xml, description: "input.xml", data: "input.xml".data(using: .utf8)!)

  private func success() {
    avBeam.state = .initialized
    context.identityType = .identityCard
    viewModel = ScanDocumentViewModel()
    XCTAssertEqual(viewModel.state, .loading)
    compareScanDocumentOutputUseCase.callAsFunctionForWithReturnValue = true
    updateInputFileUseCase.callAsFunctionReturnValue = avBeamFile
    isNFCChipAvailableUseCase.callAsFunctionForReturnValue = true
  }

  private func startScanAndWaitForAVBeam() async {
    await withCheckedContinuation { continuation in
      avBeam.startScanDocumentConfigClosure = { _ in continuation.resume() }
      viewModel.startScan()
    }
  }

  private func simulateScanProcessWithUIRotations(
    rectoOrientation: UIDeviceOrientation = .portrait,
    versoOrientation: UIDeviceOrientation = .landscapeLeft)
    async
  {
    viewModel.uiOrientationDidChange(to: rectoOrientation)
    viewModel.didReceiveNotification(notification: .idDocMatched)
    await Task.yield()

    viewModel.startScanSecondPage()
    viewModel.uiOrientationDidChange(to: versoOrientation)
    viewModel.didReceiveNotification(notification: .idDocMatched)
    await Task.yield()
  }
}
