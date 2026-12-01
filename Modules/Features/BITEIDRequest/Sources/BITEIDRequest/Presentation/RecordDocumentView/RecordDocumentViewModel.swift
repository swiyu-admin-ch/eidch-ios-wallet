import BITAVWrapper
import BITCore
import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - RecordDocumentViewModel

@MainActor
@Observable
final class RecordDocumentViewModel: ViewModel {

  // MARK: Lifecycle

  override init() {
    super.init()
    avBeam.messageDelegate = self
    avBeam.recordDocumentDelegate = self
    recordingStateManager.delegate = self
  }

  // MARK: Internal

  enum StateView: Equatable {
    case loading
    case camera
  }

  var state = StateView.loading
  var isNotificationPresented = false
  var notification: AVBeamNotification?
  var timer: Timer?
  var recordingState = RecordingState.initial

  var destination: EIDRequestDestinations?

  @ObservationIgnored @Injected(\.avBeam) var avBeam: AVBeamProtocol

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

  var buttonStateAccessibilityLabel: String {
    switch recordingState {
    case .initial:
      L10n.tkEidRequestRecordDocumentButtonInitialStateAlt(Int(recordingStateManager.recordingTimeout))
    case .recording:
      L10n.tkEidRequestRecordDocumentButtonRecordingStateAlt
    case .loading,
         .success:
      ""
    }
  }

  var title: String {
    switch scanningState {
    case .recto: L10n.tkEidRequestRecordDocumentRecto
    case .verso: L10n.tkEidRequestRecordDocumentVerso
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

  func stop() {
    avBeam.stopRecordDocument()
    try? avBeam.stopCamera()
  }

  func cancelInitialization(_ navigator: Navigator) {
    avBeam.shutdown()
    navigator.returnToCheckpointSafely(EIDRequestCheckpoints.recordDocumentInformation)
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

  func startRecordDocument() {
    do {
      let inputFile = try updateInputFileUseCase()
      let config = AVBeamRecordDocumentConfig(files: [inputFile], timeout: recordDocumentTimeout)
      let avBeam = avBeam

      recordingStateManager.startRecording()

      Task.detached { [weak self] in
        do {
          try avBeam.startRecordDocument(config: config)
          await MainActor.run {
            self?.state = .camera
          }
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

  func stopRecordDocument() {
    reset()
    avBeam.stopRecordDocument()
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.cameraAccessibilityFeedback) private var cameraAccessibilityFeedback
  @ObservationIgnored @Injected(\.scanDelay) private var scanDelay
  @ObservationIgnored @Injected(\.saveEIDRequestFilesUseCase) private var saveEIDRequestFilesUseCase
  @ObservationIgnored @Injected(\.recordDocumentTimeout) private var recordDocumentTimeout
  @ObservationIgnored @Injected(\.avBeamAppID) private var avBeamAppID
  @ObservationIgnored @Injected(\.eidRequestContext) private var context
  @ObservationIgnored @Injected(\.eidRequestFlowCoordinator) private var coordinator
  @ObservationIgnored @Injected(\.updateInputFileUseCase) private var updateInputFileUseCase: UpdateInputFileUseCaseProtocol
  @ObservationIgnored @Injected(\.recordingStateManager) private var recordingStateManager

  private func reset() {
    scanningState = .recto
    isNotificationPresented = false
    notification = nil
    recordingStateManager.stopRecording()
    timer?.invalidate()
    timer = nil
  }
}

// MARK: AVBeamMessageDelegate

extension RecordDocumentViewModel: AVBeamMessageDelegate {
  func didReceiveError(error: AVBeamError) {
    log(error)
  }

  func didReceiveNotification(notification: AVBeamNotification) {
    switch notification {
    case .initialized:
      startCamera()
      state = .camera

    case .streamingStarted:
      recordingStateManager.stopRecording()

    case .docRecordingStarted:
      // The SDK does not have an event to notify the record of one side, so we use a Timer to flip the overlay and indicate the user to turn its document
      if !recordingState.isRecording {
        return
      }

      timer?.invalidate()
      timer = .scheduledTimer(withTimeInterval: recordDocumentTimeout / 2, repeats: false, block: { [weak self] _ in
        Task { @MainActor in
          self?.scanningState = .verso
        }
      })

    default:
      break
    }
  }
}

// MARK: AVBeamRecordDocumentDelegate

extension RecordDocumentViewModel: AVBeamRecordDocumentDelegate {
  func didCompleteRecordDocument(packageResult: AVBeamPackageResult) {
    guard packageResult.data.errorCode == .none else {
      return handleError(packageResult.data.errorCode)
    }

    recordingStateManager.startProcessing()

    try? avBeam.stopCamera()

    Task {
      do {
        guard let caseId = context.caseId else { throw EIDRequestError.missingCaseId }
        let output = RecordDocumentOutput(packageResult)
        try await saveEIDRequestFilesUseCase.execute(output.files, forRequestCaseId: caseId)

        try? await Task.sleep(nanoseconds: scanDelay)
        recordingStateManager.finishProcessingSuccessfully()
        try? await Task.sleep(nanoseconds: scanDelay)

        await cameraAccessibilityFeedback.announceCameraDidStopRunning(afterProcessingFinished: false)
        destination = .avIntroSelfieVideo
      } catch {
        handleError(error)
      }
    }
  }
}

// MARK: - Error Handling

extension RecordDocumentViewModel {

  private func handleError(_ error: Error) {
    reset()
    stop()

    guard let avBeamError = error as? AVBeamError else {
      return destination = .error(.retry(log(error), retryAction))
    }

    log(avBeamError)
    destination = .error(.avBeam(avBeamError, retryAction: retryAction))
  }

  private func retryAction(_ navigator: Navigator) {
    reset()
    navigator.returnToCheckpointSafely(EIDRequestCheckpoints.recordDocumentInformation)
  }
}

// MARK: RecordingStateDelegate

extension RecordDocumentViewModel: RecordingStateDelegate {
  func read(announcement: RecordingAnnouncement) {
    let string = switch announcement {
    case .processingStarted:
      L10n.tkEidRequestRecordDocumentProcessingStartAlt
    case .processingSucceeded:
      L10n.tkEidRequestRecordDocumentProcessingFinishedAlt
    }

    var announcement = AttributedString(string)
    announcement.accessibilitySpeechAnnouncementPriority = .high
    AccessibilityNotification.Announcement(announcement).post()
  }
}
