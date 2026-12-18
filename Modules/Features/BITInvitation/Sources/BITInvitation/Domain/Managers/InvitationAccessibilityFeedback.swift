// swiftlint:disable:next no_l10n_in_domain
import BITL10n
import Spyable
import UIKit

// MARK: - InvitationAccessibilityFeedbackProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
@MainActor
protocol InvitationAccessibilityFeedbackProtocol {
  func announceCameraDidStartRunning()
  func announceCameraDidStopRunning()
  func announceQRCodeDetected()
  func announceProcessingInProgress()
}

// MARK: - InvitationAccessibilityFeedback

@MainActor
final class InvitationAccessibilityFeedback: InvitationAccessibilityFeedbackProtocol {

  // MARK: Internal

  func announceCameraDidStartRunning() {
    announce(L10n.tkQrscannerCameraFeedAlt)
  }

  func announceCameraDidStopRunning() {
    announce(L10n.tkQrscannerCameraOffAlt)
  }

  func announceQRCodeDetected() {
    announce(L10n.tkQrscannerProcessingAlt)
  }

  func announceProcessingInProgress() {
    announce(L10n.tkGlobalPleasewait)
  }

  // MARK: Private

  private func announce(_ string: String) {
    guard UIAccessibility.isVoiceOverRunning else { return }

    var announcementString = AttributedString(string)
    announcementString.accessibilitySpeechAnnouncementPriority = .high
    AccessibilityNotification.Announcement(announcementString).post()
  }
}
