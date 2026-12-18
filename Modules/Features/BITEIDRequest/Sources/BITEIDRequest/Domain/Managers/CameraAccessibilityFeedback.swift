// swiftlint:disable:next no_l10n_in_domain
import BITL10n
import BITTheming
import FactoryKit
import Spyable
import UIKit

// MARK: - CameraAccessibilityFeedbackProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
@MainActor
protocol CameraAccessibilityFeedbackProtocol {
  func announceCameraDidStopRunning(afterProcessingFinished: Bool) async
  func announceCameraStatus(_ status: String)
}

// MARK: - CameraAccessibilityFeedback

@MainActor
final class CameraAccessibilityFeedback: CameraAccessibilityFeedbackProtocol {

  // MARK: Lifecycle

  init(
    isVoiceOverRunning: @escaping @MainActor () -> Bool = { UIAccessibility.isVoiceOverRunning },
    announce: @escaping @MainActor (String, Bool) -> Void = VoiceOverAnnouncement.post)
  {
    self.isVoiceOverRunning = isVoiceOverRunning
    self.announce = announce
  }

  // MARK: Internal

  func announceCameraDidStopRunning(afterProcessingFinished: Bool) async {
    announcementDates.removeAll()

    guard isVoiceOverRunning() else { return }

    let message = afterProcessingFinished
      ? "\(L10n.tkEidRequestRecordDocumentProcessingFinishedAlt). \(L10n.eidRequestCameraOffAlt)"
      : L10n.eidRequestCameraOffAlt
    announce(message, true)

    try? await Task.sleep(for: debounceDuration)
  }

  func announceCameraStatus(_ status: String) {
    guard isVoiceOverRunning(), !status.isEmpty else { return }

    let now = Date()
    if let date = announcementDates[status], .seconds(now.timeIntervalSince(date)) < debounceDuration { return }

    announcementDates[status] = now
    announce(status, false)
  }

  // MARK: Private

  @Injected(\.cameraOffDebounceDuration) private var debounceDuration

  private let isVoiceOverRunning: @MainActor () -> Bool
  private let announce: @MainActor (String, Bool) -> Void

  private var announcementDates = [String: Date]()
}
