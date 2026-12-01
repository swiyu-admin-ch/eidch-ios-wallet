import BITAVWrapper
import BITCore
import BITL10n
import BITNavigation
import BITNetworking
import BITTheming
import FactoryKit
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - RecordSelfieViewModel

@MainActor
@Observable
final class RecordSelfieViewModel: ViewModel {

  // MARK: Lifecycle

  override init() {
    super.init()
    avBeam.messageDelegate = self
    avBeam.captureFaceDelegate = self
    recordingStateManager.delegate = self
  }

  // MARK: Internal

  enum StateView: Equatable {
    case loading
    case camera
  }

  var toast: Toast?
  var state = StateView.loading
  var recordingState = RecordingState.initial
  var notification: AVBeamNotification?

  @ObservationIgnored @Injected(\.avBeam) var avBeam: AVBeamProtocol

  var destination: EIDRequestDestinations?

  var buttonStateAccessibilityLabel: String {
    switch recordingState {
    case .initial:
      L10n.tkEidRequestRecordSelfieButtonInitialStateAlt(Int(recordingStateManager.recordingTimeout))
    case .recording:
      L10n.tkEidRequestRecordSelfieButtonRecordingStateAlt
    case .loading,
         .success:
      ""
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

  func startCamera() {
    let avBeam = avBeam
    Task.detached { [weak self] in
      do {
        try avBeam.startFrontCamera()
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

  func startRecordSelfie() {
    do {
      let inputFile = try updateInputFileUseCase()
      let config = AVBeamCaptureFaceConfig(files: [inputFile], duration: recordSelfieTimeout)
      let avBeam = avBeam

      recordingStateManager.startRecording()

      Task.detached { [weak self] in
        do {
          try avBeam.startCaptureFace(config: config)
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

  func stop() {
    avBeam.stopCaptureFace()
    try? avBeam.stopCamera()
    recordingStateManager.stopRecording()
  }

  func stopRecordSelfie() {
    reset()
    avBeam.stopCaptureFace()
  }

  func cancelInitialization(_ navigator: Navigator) {
    avBeam.shutdown()
    navigator.returnToCheckpointSafely(EIDRequestCheckpoints.recordSelfieInformation)
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.cameraAccessibilityFeedback) private var cameraAccessibilityFeedback
  @ObservationIgnored @Injected(\.eidRequestContext) private var context

  @ObservationIgnored @Injected(\.saveEIDRequestFilesUseCase) private var saveEIDRequestFilesUseCase
  @ObservationIgnored @Injected(\.recordSelfieTimeout) private var recordSelfieTimeout
  @ObservationIgnored @Injected(\.avBeamAppID) private var avBeamAppID
  @ObservationIgnored @Injected(\.scanDelay) private var scanDelay
  @ObservationIgnored @Injected(\.eidRequestFlowCoordinator) private var coordinator
  @ObservationIgnored @Injected(\.updateInputFileUseCase) private var updateInputFileUseCase: UpdateInputFileUseCaseProtocol
  @ObservationIgnored @Injected(\.recordingStateManager) private var recordingStateManager

  private func reset() {
    toast = nil
    notification = nil
    recordingStateManager.stopRecording()
  }

  private func stopCamera() throws {
    avBeam.stopCaptureFace()
    try avBeam.stopCamera()
  }
}

// MARK: AVBeamMessageDelegate

extension RecordSelfieViewModel: AVBeamMessageDelegate {

  func didReceiveError(error: AVBeamError) {
    log(error)
  }

  func didReceiveNotification(notification: AVBeamNotification) {
    switch notification {
    case .initialized:
      startCamera()
    case .faceCapturingStopped:
      toast = nil
      self.notification = nil
    case .faceCapturingStarted:
      recordingStateManager.startRecording()
    default:
      toast = Toast(notification.localizedDescription)
      self.notification = notification
    }
  }
}

// MARK: AVBeamCaptureFaceDelegate

extension RecordSelfieViewModel: AVBeamCaptureFaceDelegate {
  func didCompleteCaptureFace(packageResult: AVBeamPackageResult) {
    guard packageResult.data.errorCode == .none else {
      return handleError(packageResult.data.errorCode)
    }

    recordingStateManager.startProcessing()

    Task {
      do {
        guard let caseId = context.caseId else { throw EIDRequestError.missingCaseId }
        let output = RecordSelfieOutput(packageResult)
        try await saveEIDRequestFilesUseCase.execute(output.files, forRequestCaseId: caseId)

        try? await Task.sleep(nanoseconds: scanDelay)
        recordingStateManager.finishProcessingSuccessfully()
        try? await Task.sleep(nanoseconds: scanDelay)

        try stopCamera()
        await cameraAccessibilityFeedback.announceCameraDidStopRunning(afterProcessingFinished: false)
        destination = .submitEidRequest
      } catch {
        handleError(error)
      }
    }
  }
}

// MARK: - Error Handling

extension RecordSelfieViewModel {

  private func handleError(_ error: Error) {
    stop()

    guard let avBeamError = error as? AVBeamError else {
      return destination = .error(.retry(log(error), retryAction))
    }

    log(avBeamError)
    destination = .error(.avBeam(avBeamError, retryAction: retryAction))
  }

  private func retryAction(_ navigator: Navigator) {
    reset()
    navigator.returnToCheckpointSafely(EIDRequestCheckpoints.recordSelfieInformation)
  }
}

// MARK: RecordingStateDelegate

extension RecordSelfieViewModel: RecordingStateDelegate {
  func read(announcement: RecordingAnnouncement) {
    let string = switch announcement {
    case .processingStarted:
      L10n.tkEidRequestRecordSelfieProcessingStartAlt
    case .processingSucceeded:
      L10n.tkEidRequestRecordSelfieProcessingFinishedAlt
    }

    var announcement = AttributedString(string)
    announcement.accessibilitySpeechAnnouncementPriority = .high
    AccessibilityNotification.Announcement(announcement).post()
  }
}
