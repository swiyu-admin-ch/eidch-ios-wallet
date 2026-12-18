// swiftlint:disable implicitly_unwrapped_optional force_unwrapping init_with_name
import BITCore
import BITL10n
import FactoryKit
import NavigatorUI
import Spyable
import SwiftUI
import UIKit
import XCTest
@testable import BITAVWrapper
@testable import BITEIDRequest
@testable import BITEIDRequestShared
@testable import BITTestingCore
@testable import BITTheming

// MARK: - RecordDocumentViewModelTests

@MainActor
class RecordDocumentViewModelTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()

    Container.shared.reset()

    let avBeam = AVBeamProtocolSpy()
    self.avBeam = avBeam
    let updateInputFileUseCase = UpdateInputFileUseCaseProtocolSpy()
    self.updateInputFileUseCase = updateInputFileUseCase
    let saveEIDRequestFilesUseCase = SaveEIDRequestFilesUseCaseProtocolSpy()
    self.saveEIDRequestFilesUseCase = saveEIDRequestFilesUseCase
    let fetchEIDRequestCaseUseCase = FetchEIDRequestCaseUseCaseProtocolSpy()
    self.fetchEIDRequestCaseUseCase = fetchEIDRequestCaseUseCase
    let context = EIDRequestContext()
    self.context = context
    let cameraAccessibilityFeedback = CameraAccessibilityFeedbackProtocolSpy()
    self.cameraAccessibilityFeedback = cameraAccessibilityFeedback
    let appId = appId

    Container.shared.cameraAccessibilityFeedback.register { cameraAccessibilityFeedback }
    Container.shared.avBeam.register { avBeam }
    Container.shared.saveEIDRequestFilesUseCase.register { saveEIDRequestFilesUseCase }
    Container.shared.fetchEIDRequestCaseUseCase.register { fetchEIDRequestCaseUseCase }
    Container.shared.eidRequestContext.register { context }
    Container.shared.recordDocumentTimeout.register { 10.0 }
    Container.shared.avBeamAppID.register { appId }
    Container.shared.updateInputFileUseCase.register { updateInputFileUseCase }
    Container.shared.eidRequestFlowCoordinator.register { EIDRequestFlowCoordinatorProtocolSpy() }

    success()
  }

  override func tearDown() async throws {
    Container.shared.reset()
    try await super.tearDown()
  }

  func testInitialization_isLoading() {
    XCTAssertTrue(viewModel.isLoading)
    XCTAssertEqual(viewModel.scanningState, .recto)
    XCTAssertFalse(viewModel.isNotificationPresented)
    XCTAssertNil(viewModel.notification)
    XCTAssertEqual(viewModel.recordingState, .initial)
    XCTAssertNil(avBeam.messageDelegate)
    XCTAssertNil(avBeam.recordDocumentDelegate)
  }

  // MARK: - State Management Tests

  func testTitle_returnsCorrectTitle() {
    XCTAssertEqual(viewModel.title, L10n.tkEidRequestRecordDocumentRecto)

    viewModel.scanningState = .verso
    XCTAssertEqual(viewModel.title, L10n.tkEidRequestRecordDocumentVerso)
  }

  func testOverlayImage_identityCard_returnsCorrectImages() {
    context.identityType = .identityCard

    let overlayImages = viewModel.overlayImage
    // Test that images are returned (specific image testing depends on Assets implementation)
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

  // MARK: - Camera Tests

  func testStartCamera_success_startsCamera() async {
    viewModel.startCamera()

    // Wait for async task to complete
    try? await Task.sleep(nanoseconds: 600_000_000)

    XCTAssertTrue(avBeam.startCameraCalled)
    XCTAssertEqual(viewModel.recordingState, .initial)
  }

  func testStartCamera_registersDelegates() {
    viewModel.startCamera()

    XCTAssertTrue(avBeam.messageDelegate === viewModel)
    XCTAssertTrue(avBeam.recordDocumentDelegate === viewModel)
  }

  func testStartCamera_afterStop_registersDelegatesAgain() {
    viewModel.startCamera()
    viewModel.stop()

    viewModel.startCamera()

    XCTAssertTrue(avBeam.messageDelegate === viewModel)
    XCTAssertTrue(avBeam.recordDocumentDelegate === viewModel)
  }

  func testStop_removesDelegates() {
    viewModel.startCamera()

    viewModel.stop()

    XCTAssertNil(avBeam.messageDelegate)
    XCTAssertNil(avBeam.recordDocumentDelegate)
  }

  // MARK: - Record Tests

  func testStartRecordDocument_success_callsAVBeamWithCorrectConfig() async throws {
    viewModel.startRecordDocument()

    // Wait for async task to complete
    try? await Task.sleep(nanoseconds: 1_000_000_000)

    XCTAssertTrue(avBeam.startRecordDocumentConfigCalled)
    XCTAssertEqual(updateInputFileUseCase.callAsFunctionCallsCount, 1)
    let config = avBeam.startRecordDocumentConfigReceivedConfig
    XCTAssertNotNil(config)
    XCTAssertEqual(config?.timeout, 10.0)
    XCTAssertTrue(try XCTUnwrap(config?.files.contains(avBeamFile)))
  }

  func testStopRecordDocument_stopScan() {
    viewModel.stopRecordDocument()

    XCTAssertEqual(viewModel.scanningState, .recto)
    XCTAssertEqual(viewModel.recordingState, .initial)
    XCTAssertEqual(viewModel.isNotificationPresented, false)
    XCTAssertNil(viewModel.notification)
    XCTAssertTrue(avBeam.stopRecordDocumentCalled)
  }

  // MARK: - Stop and Close Tests

  func testStop_callsAVBeamStopRecordDocumentAndStopCamera() {
    viewModel.stop()

    XCTAssertTrue(avBeam.stopRecordDocumentCalled)
    XCTAssertTrue(avBeam.stopCameraCalled)
  }

  // MARK: - AVBeamMessageDelegate Tests

  func testDidReceiveNotification_docRecordingStarted_setsTimer() async {
    viewModel.startRecordDocument()
    viewModel.didReceiveNotification(notification: .docRecordingStarted)

    await Task.yield()

    XCTAssertNotNil(viewModel.timer)
  }

  func testDidReceiveNotification_defaultCase_announcesCameraStatus() {
    let testNotification = AVBeamNotification.dataDecrypted

    viewModel.didReceiveNotification(notification: testNotification)

    XCTAssertEqual(cameraAccessibilityFeedback.announceCameraStatusReceivedStatus, testNotification.localizedDescription)
  }

  func testDidReceiveNotification_streamingStarted_stopsLoading() {
    viewModel.didReceiveNotification(notification: .streamingStarted)

    XCTAssertFalse(viewModel.isLoading)
  }

  // MARK: - AVBeamRecordDocumentDelegate Tests

  func testDidCompleteRecordDocument_success_navigates() async {
    let packageResult = AVBeamPackageResult(.init())

    viewModel.didCompleteRecordDocument(packageResult: packageResult)

    // Wait for async completion
    try? await Task.sleep(nanoseconds: 100_000_000)

    XCTAssertEqual(viewModel.recordingState, .success)
    XCTAssertEqual(viewModel.destination, .avIntroSelfieVideo)
    XCTAssertEqual(cameraAccessibilityFeedback.announceCameraDidStopRunningAfterProcessingFinishedCallsCount, 1)
    XCTAssertEqual(cameraAccessibilityFeedback.announceCameraDidStopRunningAfterProcessingFinishedReceivedAfterProcessingFinished, false)
  }

  // MARK: Private

  private var requestCase: EIDRequestCase = .Mock.sampleAVReady
  private var viewModel: RecordDocumentViewModel!
  private var avBeam: AVBeamProtocolSpy!
  private var cameraAccessibilityFeedback: CameraAccessibilityFeedbackProtocolSpy!
  private var saveEIDRequestFilesUseCase: SaveEIDRequestFilesUseCaseProtocolSpy!
  private var fetchEIDRequestCaseUseCase: FetchEIDRequestCaseUseCaseProtocolSpy!
  private var context: EIDRequestContext!
  private var updateInputFileUseCase: UpdateInputFileUseCaseProtocolSpy!

  private let appId = "test-app-id"
  private let avBeamFile = AVBeamFile(type: .xml, description: "input.xml", data: "input.xml".data(using: .utf8)!)

  private func success() {
    context.caseId = "test-case-id"
    context.identityType = .identityCard
    fetchEIDRequestCaseUseCase.executeCaseIdReturnValue = requestCase
    viewModel = RecordDocumentViewModel()
    XCTAssertTrue(viewModel.isLoading)
    updateInputFileUseCase.callAsFunctionReturnValue = avBeamFile
  }

}

// swiftlint:enable implicitly_unwrapped_optional force_unwrapping
