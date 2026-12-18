import SwiftUI
import UIKit

// MARK: - VoiceOverAnnouncement

@MainActor
public enum VoiceOverAnnouncement {

  public static func post(_ message: String) {
    post(message, isHighPriority: true)
  }

  public static func post(_ message: String, isHighPriority: Bool) {
    guard UIAccessibility.isVoiceOverRunning else { return }

    var announcement = AttributedString(message)
    if isHighPriority {
      announcement.accessibilitySpeechAnnouncementPriority = .high
    }
    AccessibilityNotification.Announcement(announcement).post()
  }

}
