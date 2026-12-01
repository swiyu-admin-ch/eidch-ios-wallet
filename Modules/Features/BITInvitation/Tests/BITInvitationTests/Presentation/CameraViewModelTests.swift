// swiftlint:disable implicitly_unwrapped_optional force_unwrapping
import AVFoundation
import BITJWT
import FactoryKit
import FactoryTesting
import Observation
import Testing
@testable import BITAnalytics
@testable import BITCore
@testable import BITCredential
@testable import BITInvitation
@testable import BITOpenID
@testable import BITPresentation
@testable import BITSdJWT
@testable import BITTestingCore
@testable import BITTheming

// MARK: - CameraViewModelTests

@MainActor
@Suite(.container)
struct CameraViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    success()
    viewModel = CameraViewModel()
    viewModel.cameraManager = cameraManager
  }

  // MARK: Internal

  @Test
  func withInitialData() {
    #expect(viewModel.state == .stopped)
    #expect(!viewModel.isTorchEnabled)
    #expect(viewModel.notificationState == nil)
    #expect(viewModel.error == nil)
    #expect(viewModel.errorCode == nil)
    #expect(viewModel.currentError == nil)
    #expect(viewModel.destination == nil)
    #expect(!viewModel.isScanning)
  }

  @Test
  func stopScanning_stopsCamera() async {
    await viewModel.onCameraPermissionChange(.authorized)
    viewModel.isTorchEnabled = true

    viewModel.stopScanning()

    #expect(viewModel.state == .stopped)
    #expect(!cameraManager.session.isRunning)
    #expect(cameraManager.stopCallCount == 1)
    #expect(!viewModel.isScanning)
    #expect(!viewModel.isTorchEnabled)
  }

  @Test
  func startScanning_resets() async {
    await viewModel.onCameraPermissionChange(.authorized)
    viewModel.state = .completed(Self.url)
    viewModel.notificationState = .failure(error: TestingError.error)
    viewModel.destination = .betaId

    viewModel.startScanning()

    #expect(viewModel.state == .scanning)
    #expect(viewModel.notificationState == nil)
    #expect(viewModel.destination == nil)
    #expect(viewModel.isScanning)
    #expect(cameraManager.session.isRunning)
  }

  @Test
  func closeTipView_closesTip() {
    viewModel.notificationState = .tip

    viewModel.closeTipView()

    #expect(viewModel.notificationState == nil)
  }

  @Test
  func toggleTorch_toggles() {
    viewModel.toggleTorch()
    #expect(viewModel.isTorchEnabled)

    viewModel.toggleTorch()
    #expect(!viewModel.isTorchEnabled)
  }

  @Test
  func onAppear_withoutPermission_noScanning() async {
    await viewModel.onAppear()

    #expect(viewModel.state == .stopped)
    #expect(!cameraManager.startCalled)
  }

  @Test
  func cameraPermissionChange_authorized_startsScanning() async {
    await viewModel.onCameraPermissionChange(.authorized)

    #expect(viewModel.state == .scanning)
    #expect(viewModel.notificationState == nil)
    #expect(cameraManager.configureCallCount == 1)
    #expect(cameraManager.startCallCount == 1)
  }

  @Test
  func cameraPermissionChange_denied_notScanning() async {
    await viewModel.onCameraPermissionChange(.denied)
    await viewModel.onAppear()

    #expect(!viewModel.isScanning)
    #expect(!cameraManager.session.isRunning)
    #expect(!cameraManager.configureCalled)
    #expect(!cameraManager.startCalled)
  }

  @Test
  func onCameraPermissionChange_denied_authorized_setsScanning() async {
    await viewModel.onCameraPermissionChange(.authorized)
    viewModel.isTorchEnabled = true

    await viewModel.onCameraPermissionChange(.denied)

    #expect(!viewModel.isScanning)
    #expect(!viewModel.isTorchEnabled)
    #expect(!cameraManager.session.isRunning)
    #expect(cameraManager.stopCallCount == 1)

    await viewModel.onCameraPermissionChange(.authorized)

    #expect(viewModel.isScanning)
    #expect(cameraManager.session.isRunning)
    #expect(cameraManager.startCallCount == 2)
  }

  @Test
  func onAppear_emptyWallet_showsTip() async {
    getCredentialsCountUseCase.callAsFunctionReturnValue = 0

    await viewModel.onCameraPermissionChange(.authorized)

    #expect(viewModel.state == .scanning)
    #expect(viewModel.notificationState == .tip)
  }

  @Test
  func onAppear_credentialCountThrows_showsTip() async {
    getCredentialsCountUseCase.callAsFunctionThrowableError = TestingError.error

    await viewModel.onCameraPermissionChange(.authorized)

    #expect(viewModel.state == .scanning)
    #expect(viewModel.notificationState == .tip)
    #expect(cameraManager.session.isRunning)
    #expect(getCredentialsCountUseCase.callAsFunctionCallsCount == 1)
    #expect(accessibilityFeedback.announceCameraDidStartRunningCallsCount == 1)
  }

  @Test
  func onCodeDetected_validInvitation_opensLoadingScreen() async {
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .presentation

    await viewModel.onCodeDetected(Self.url.absoluteString)

    #expect(parseInvitationUseCase.callAsFunctionUrlReceivedUrl == Self.url)
    #expect(viewModel.state == .completed(Self.url))
    #expect(viewModel.destination == .loading(Self.url, origin: .scan))
    #expect(viewModel.notificationState == nil)
    #expect(!viewModel.isLoading)
    #expect(!cameraManager.session.isRunning)
  }

  @Test(.timeLimit(.minutes(1)))
  func onCodeDetected_validInvitation_keepsCameraRunningDuringScannerDelay() async {
    Container.shared.scannerDelay.register { .milliseconds(100) }
    let viewModel = CameraViewModel()
    viewModel.cameraManager = cameraManager
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .presentation

    let detection = Task { await viewModel.onCodeDetected(Self.url.absoluteString) }
    while viewModel.state == .scanning {
      await Task.yield()
    }

    #expect(viewModel.state == .detected(Self.url))
    #expect(cameraManager.session.isRunning)
    #expect(viewModel.isLoading)
    #expect(!viewModel.isScanning)
    #expect(viewModel.destination == nil)
    viewModel.stopScanning()
    await detection.value
  }

  @Test(.timeLimit(.minutes(1)))
  func stopScanning_duringScannerDelay_doesNotOpenLoadingScreen() async {
    Container.shared.scannerDelay.register { .milliseconds(100) }
    let viewModel = CameraViewModel()
    viewModel.cameraManager = cameraManager
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .presentation
    let detection = Task { await viewModel.onCodeDetected(Self.url.absoluteString) }
    while viewModel.state == .scanning {
      await Task.yield()
    }

    viewModel.stopScanning()
    await detection.value

    #expect(viewModel.state == .stopped)
    #expect(viewModel.destination == nil)
    #expect(!viewModel.isLoading)
    #expect(!cameraManager.session.isRunning)
  }

  @Test
  func onCodeDetected_validInvitation_announcesScannedInsteadOfCameraOff() async {
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .presentation

    await viewModel.onCodeDetected(Self.url.absoluteString)
    viewModel.stopScanning()

    #expect(accessibilityFeedback.announceQRCodeDetectedCallsCount == 1)
    #expect(!accessibilityFeedback.announceCameraDidStopRunningCalled)
  }

  @Test
  func stopScanning_whileScanning_announcesCameraOff() async {
    await viewModel.onCameraPermissionChange(.authorized)

    viewModel.stopScanning()

    #expect(accessibilityFeedback.announceCameraDidStopRunningCallsCount == 1)
    #expect(!accessibilityFeedback.announceQRCodeDetectedCalled)
  }

  @Test
  func onCodeDetected_wrongScheme_showsToastAndKeepsScanning() async {
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlThrowableError = ProcessInvitationUseCaseError.wrongScheme

    await viewModel.onCodeDetected(Self.url.absoluteString)

    #expect(viewModel.error as? InvitationError == .invalidQRCode())
    #expect(viewModel.notificationState == .failure(error: InvitationError.invalidQRCode()))
    #expect(viewModel.errorCode == nil)
    #expect(viewModel.isScanning)
    #expect(viewModel.destination == nil)
    #expect(!analytics.logErrorEventCalled)
  }

  @Test
  func onCodeDetected_undecodableOffer_showsToastWithCode() async throws {
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlThrowableError = TestingError.error

    await viewModel.onCodeDetected(Self.url.absoluteString)

    #expect(viewModel.notificationState == .failure(error: InvitationError.invalidQRCode()))
    #expect(viewModel.isScanning)
    #expect(viewModel.destination == nil)
    let event = try #require(analytics.logErrorEventReceivedErrorEvent as? AppErrorEvent)
    #expect(viewModel.errorCode?.contains(event.displayCode) == true)
  }

  @Test
  func onCodeDetected_notScanning_isIgnored() async {
    await viewModel.onCodeDetected(Self.url.absoluteString)

    #expect(!parseInvitationUseCase.callAsFunctionUrlCalled)
    #expect(viewModel.destination == nil)
  }

  @Test
  func onCodeDetected_sameCodeTwice_isParsedOnce() async {
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlThrowableError = ProcessInvitationUseCaseError.wrongScheme

    await viewModel.onCodeDetected(Self.url.absoluteString)
    await viewModel.onCodeDetected(Self.url.absoluteString)

    #expect(parseInvitationUseCase.callAsFunctionUrlCallsCount == 1)
  }

  @Test
  func onAppear_afterReturningFromLoadingScreen_resumesScanning() async {
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .presentation
    await viewModel.onCodeDetected(Self.url.absoluteString)

    viewModel.stopScanning()
    await viewModel.onAppear()

    #expect(viewModel.isScanning)
    #expect(viewModel.destination == nil)
    #expect(cameraManager.session.isRunning)
  }

  @Test
  func onCodeDetected_sameCodeAfterReturningFromLoadingScreen_isIgnored() async {
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .presentation
    await viewModel.onCodeDetected(Self.url.absoluteString)
    viewModel.stopScanning()
    await viewModel.onAppear()

    await viewModel.onCodeDetected(Self.url.absoluteString)

    #expect(parseInvitationUseCase.callAsFunctionUrlCallsCount == 1)
    #expect(viewModel.isScanning)
    #expect(viewModel.destination == nil)
  }

  @Test(.timeLimit(.minutes(1)))
  func onCodeDetected_sameCodeAfterIgnoreIntervalOnScanner_opensLoadingScreen() async {
    Container.shared.repeatedCodeIgnoreInterval.register { .zero }
    let viewModel = CameraViewModel()
    viewModel.cameraManager = cameraManager
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .presentation
    await viewModel.onCodeDetected(Self.url.absoluteString)
    viewModel.stopScanning()
    await viewModel.onAppear()

    while parseInvitationUseCase.callAsFunctionUrlCallsCount < 2 {
      await Task.yield()
      await viewModel.onCodeDetected(Self.url.absoluteString)
    }

    #expect(viewModel.destination == .loading(Self.url, origin: .scan))
  }

  @Test(.timeLimit(.minutes(1)))
  func onCodeDetected_sameInvalidCodeAfterIgnoreInterval_isParsedAgain() async {
    Container.shared.repeatedCodeIgnoreInterval.register { .zero }
    let viewModel = CameraViewModel()
    viewModel.cameraManager = cameraManager
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlThrowableError = ProcessInvitationUseCaseError.wrongScheme
    await viewModel.onCodeDetected(Self.url.absoluteString)

    while parseInvitationUseCase.callAsFunctionUrlCallsCount < 2 {
      await Task.yield()
      await viewModel.onCodeDetected(Self.url.absoluteString)
    }

    #expect(viewModel.isScanning)
    #expect(viewModel.notificationState == .failure(error: InvitationError.invalidQRCode()))
  }

  @Test
  func onCodeDetected_otherCodeAfterReturningFromLoadingScreen_opensLoadingScreen() async {
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .presentation
    await viewModel.onCodeDetected(Self.url.absoluteString)
    viewModel.stopScanning()
    await viewModel.onAppear()

    await viewModel.onCodeDetected(Self.otherURL.absoluteString)

    #expect(parseInvitationUseCase.callAsFunctionUrlCallsCount == 2)
    #expect(viewModel.destination == .loading(Self.otherURL, origin: .scan))
  }

  @Test
  func startScanning_afterError_clearsError() async throws {
    await viewModel.onCameraPermissionChange(.authorized)
    parseInvitationUseCase.callAsFunctionUrlThrowableError = TestingError.error
    await viewModel.onCodeDetected(Self.url.absoluteString)
    try #require(viewModel.errorCode != nil)

    viewModel.startScanning()

    #expect(viewModel.error == nil)
    #expect(viewModel.errorCode == nil)
    #expect(viewModel.notificationState == nil)
    #expect(viewModel.isScanning)
  }

  // MARK: Private

  private nonisolated static let url = URL(string: "openid4vp://url")!
  private nonisolated static let otherURL = URL(string: "openid4vp://other")!

  private var getCredentialsCountUseCase: GetCredentialsCountUseCaseProtocolSpy!
  private var parseInvitationUseCase: ParseInvitationUseCaseProtocolSpy!
  private var accessibilityFeedback: InvitationAccessibilityFeedbackProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!
  private var cameraManager: MockCameraManager!
  private var viewModel: CameraViewModel!

  private mutating func registerMocks() {
    let getCredentialsCountUseCase = GetCredentialsCountUseCaseProtocolSpy()
    self.getCredentialsCountUseCase = getCredentialsCountUseCase
    let parseInvitationUseCase = ParseInvitationUseCaseProtocolSpy()
    self.parseInvitationUseCase = parseInvitationUseCase
    let accessibilityFeedback = InvitationAccessibilityFeedbackProtocolSpy()
    self.accessibilityFeedback = accessibilityFeedback
    let analytics = AnalyticsProtocolSpy()
    self.analytics = analytics

    Container.shared.parseInvitationUseCase.register { parseInvitationUseCase }
    Container.shared.getCredentialsCountUseCase.register { getCredentialsCountUseCase }
    Container.shared.accessibilityFeedback.register { accessibilityFeedback }
    Container.shared.analytics.register { analytics }
    Container.shared.scannerDelay.register { .zero }

    cameraManager = MockCameraManager()
  }

  private func success() {
    getCredentialsCountUseCase.callAsFunctionReturnValue = 1
  }

}
