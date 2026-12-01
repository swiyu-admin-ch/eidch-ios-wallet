import BITL10n
import FactoryKit
import Spyable
import UIKit

// MARK: - CameraAccessibilityFeedbackProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
@MainActor
protocol CameraAccessibilityFeedbackProtocol {
  func announceCameraDidStopRunning(afterProcessingFinished: Bool) async
}

// MARK: - CameraAccessibilityFeedback

@MainActor
final class CameraAccessibilityFeedback: CameraAccessibilityFeedbackProtocol {

  // MARK: Internal

  func announceCameraDidStopRunning(afterProcessingFinished: Bool) async {
    guard UIAccessibility.isVoiceOverRunning else { return }

    let message = afterProcessingFinished
      ? "\(L10n.tkEidRequestRecordDocumentProcessingFinishedAlt). \(L10n.eidRequestCameraOffAlt)"
      : L10n.eidRequestCameraOffAlt
    var announcement = AttributedString(message)
    announcement.accessibilitySpeechAnnouncementPriority = .high
    AccessibilityNotification.Announcement(announcement).post()

    try? await Task.sleep(for: debounceDuration)
  }

  // MARK: Private

  @Injected(\.cameraOffDebounceDuration) private var debounceDuration
}
