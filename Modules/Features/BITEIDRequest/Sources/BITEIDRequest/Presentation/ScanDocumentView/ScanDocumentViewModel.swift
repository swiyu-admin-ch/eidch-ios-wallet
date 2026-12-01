import BITAnalytics
import BITAVWrapper
import BITCore
import BITL10n
import BITTheming
import FactoryKit
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - ScanDocumentViewModel

@MainActor
@Observable
final class ScanDocumentViewModel: ViewModel, Vibrating {

  // MARK: Lifecycle

  override init() {
    super.init()
    avBeam.messageDelegate = self
    avBeam.scanDocumentDelegate = self
  }

  // MARK: Internal

  enum StateView: Equatable {
    case loading
    case camera
  }

  var state = StateView.loading
  var isNotificationPresented = false
  var notification: AVBeamNotification?
  var buttonState = RecordingState.initial
  var destination: EIDRequestDestinations?

  @ObservationIgnored @Injected(\.avBeam) var avBeam: AVBeamProtocol

  var scanFrame = CGRect.zero

  var scanningState = ScanningState.recto

  var overlayImage: (front: Image, back: Image) {
    let image: (ImageAsset, ImageAsset) =
      switch context.identityType {
      case .passport:
        (Assets.Camera.passportFront, Assets.Camera.passportBack)
      default:
        (Assets.Camera.idFront, Assets.Camera.idBack)
      }
    return (image.0.swiftUIImage, image.1.swiftUIImage)
  }

  var title: String {
    switch (context.identityType, scanningState) {
    case (.passport, _): L10n.eidRequestMrzScannerPassportScreenTitle
    case (_, .recto): L10n.tkEidRequestMrzScannerRecto
    case (_, .verso): L10n.tkEidRequestMrzScannerVerso
    }
  }

  var buttonStateAccessibilityLabel: String {
    switch buttonState {
    case .initial: L10n.tkEidRequestScanDocumentButtonInitialStateAlt
    case .recording: L10n.tkEidRequestScanDocumentButtonRecordStateAlt
    case .loading,
         .success: ""
    }
  }

  func checkInitializationState() {
    switch avBeam.state {
    case .notInitialized:
      avBeam.shutdown()

      do {
        let config = AVBeamInitConfig(appId: avBeamAppID)
        try avBeam.initialize(using: config)
      } catch {
        handleError(error)
      }

    case .initializing:
      state = .loading

    case .initialized:
      startCamera()
    }
  }

  func cancelInitialization(_ navigator: Navigator) {
    avBeam.shutdown()
    navigator.returnToCheckpointSafely(EIDRequestCheckpoints.scanDocumentInformation)
  }

  func stop() {
    avBeam.stopScanDocument()
    try? avBeam.stopCamera()
  }

  func startCamera() {
    let avBeam = avBeam

    Task.detached { [weak self] in
      do {
        try avBeam.startCamera()
        await MainActor.run {
          self?.state = .camera
        }
      } catch {
        await MainActor.run {
          self?.handleError(error)
        }
      }
    }
  }

  func startScan() {
    buttonState = .recording()

    if scanningState == .verso {
      return avBeam.notifySecondScan()
    }
    do {
      let inputFile = try updateInputFileUseCase()
      let config = AVBeamScanDocumentConfig(
        files: [inputFile],
        scanFrame: scanFrame,
        timeout: 15,
        isDocumentSideChangeNotificationExpected: isDocumentSideChangeNotificationExpected)
      let avBeam = avBeam

      Task.detached { [weak self] in
        do {
          try avBeam.startScanDocument(config: config)
        } catch {
          await MainActor.run {
            self?.handleError(error)
          }
        }
      }
    } catch {
      handleError(error)
    }
  }

  func stopScan() {
    buttonState = .initial
    reset()
    avBeam.stopScanDocument()
  }

  func startScanSecondPage() {
    buttonState = .initial
    scanningState = .verso
  }

  func uiOrientationDidChange(to orientation: UIDeviceOrientation) {
    uiOrientation = orientation
  }

  // MARK: Private

  private var uiOrientation: UIDeviceOrientation?
  private var scanningOrientiations = [ScanningState: UIDeviceOrientation]()

  @ObservationIgnored @Injected(\.cameraAccessibilityFeedback) private var cameraAccessibilityFeedback
  @ObservationIgnored @Injected(\.scanDelay) private var scanDelay
  @ObservationIgnored @Injected(\.avBeamAppID) private var avBeamAppID
  @ObservationIgnored @Injected(\.eidRequestContext) private var context
  @ObservationIgnored @Injected(\.eidRequestFlowCoordinator) private var coordinator
  @ObservationIgnored @Injected(\.updateInputFileUseCase) private var updateInputFileUseCase: UpdateInputFileUseCaseProtocol
  @ObservationIgnored @Injected(\.isNFCChipAvailableUseCase) private var isNFCChipAvailableUseCase: IsNFCChipAvailableUseCaseProtocol

  private var isDocumentSideChangeNotificationExpected: Bool {
    context.identityType != .passport
  }

  private func reset() {
    scanningState = .recto
    isNotificationPresented = false
    notification = nil
    buttonState = .initial
  }

  private func showSuccessButtonState() async {
    buttonState = .success
    try? await Task.sleep(nanoseconds: scanDelay)
  }

  private func handleScanDocumentOutput(_ output: ScanDocumentOutput) async throws {
    vibrate(.success)
    try? await Task.sleep(nanoseconds: scanDelay)
    await showSuccessButtonState()

    destination = if try isNFCChipAvailableUseCase(for: output) {
      .scanDocumentSubmit(output)
    } else {
      .noChipDocument(output.identityType)
    }
  }
}

// MARK: AVBeamMessageDelegate

extension ScanDocumentViewModel: AVBeamMessageDelegate {

  // MARK: Internal

  func didReceiveError(error: AVBeamError) {
    log(error)
  }

  func didReceiveNotification(notification: AVBeamNotification) {
    switch notification {
    case .initialized:
      startCamera()

    case .idDetectionDone,
         .idDocNotMatched,
         .idRecognitionStopped:
      break

    case .streamingStarted:
      buttonState = .initial

    case .idDocMatched:
      catchUIOrientationOnDocumentScan()

    case .idNeedSecondPageForMatching:
      Task { [weak self] in
        guard let self else { return }
        await cameraAccessibilityFeedback.announceCameraDidStopRunning(afterProcessingFinished: false)
        destination = .scanDocumentSecondPageInstructions(Callback(handler: { [weak self] in self?.startScanSecondPage() }))
        vibrate(.success)
      }

    default:
      isNotificationPresented = true
      self.notification = notification
    }
  }

  // MARK: Private

  private func catchUIOrientationOnDocumentScan() {
    scanningOrientiations[scanningState] = uiOrientation
  }
}

// MARK: AVBeamScanDocumentDelegate

extension ScanDocumentViewModel: AVBeamScanDocumentDelegate {
  func didCompleteScanDocument(packageResult: AVBeamPackageResult) {
    guard packageResult.data.errorCode == .none else {
      return handleError(packageResult.data.errorCode)
    }

    buttonState = .loading

    try? avBeam.stopCamera()
    isNotificationPresented = false
    notification = nil

    Task {
      do {
        await cameraAccessibilityFeedback.announceCameraDidStopRunning(afterProcessingFinished: true)

        let output = try ScanDocumentOutput(
          packageResult,
          scanningOrientiations: scanningOrientiations,
          identityType: context.identityType ?? .identityCard)
        try await handleScanDocumentOutput(output)
      } catch {
        handleError(error)
      }
    }
  }
}

// MARK: - Error Handling

extension ScanDocumentViewModel {
  private func handleError(_ error: Error) {
    stop()

    guard let avBeamError = error as? AVBeamError else {
      return destination = .error(.retry(log(error), retryHandler()))
    }

    log(avBeamError)
    destination = .error(.avBeam(avBeamError, retryAction: retryHandler()))
  }

  private func retryHandler() -> NavigatorAction {
    { [weak self] navigator in
      self?.reset()
      navigator.returnToCheckpointSafely(EIDRequestCheckpoints.scanDocumentInformation)
    }
  }
}
