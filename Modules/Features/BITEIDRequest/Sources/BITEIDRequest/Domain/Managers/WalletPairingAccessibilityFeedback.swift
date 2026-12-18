import BITTheming
import Foundation
import Spyable

// MARK: - WalletPairingAccessibilityFeedbackProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
@MainActor
protocol WalletPairingAccessibilityFeedbackProtocol {
  func startAnnouncing(_ message: String)

  func stopAnnouncing()
}

// MARK: - WalletPairingAccessibilityFeedback

@MainActor
final class WalletPairingAccessibilityFeedback: WalletPairingAccessibilityFeedbackProtocol {

  // MARK: Lifecycle

  init(
    announcementInterval: Duration = .seconds(5),
    announce: @escaping @MainActor (String) -> Void = VoiceOverAnnouncement.post)
  {
    self.announcementInterval = announcementInterval
    self.announce = announce
  }

  isolated deinit {
    announcementTask?.cancel()
  }

  // MARK: Internal

  func startAnnouncing(_ message: String) {
    announcementTask?.cancel()
    let announce = announce
    let interval = announcementInterval
    announcementTask = Task {
      while !Task.isCancelled {
        announce(message)
        try? await Task.sleep(for: interval)
      }
    }
  }

  func stopAnnouncing() {
    announcementTask?.cancel()
    announcementTask = nil
  }

  // MARK: Private

  private let announcementInterval: Duration
  private let announce: @MainActor (String) -> Void

  private var announcementTask: Task<Void, Never>?
}
