import Foundation
import Testing
@testable import BITEIDRequest

// MARK: - WalletPairingAccessibilityFeedbackTests

@MainActor
struct WalletPairingAccessibilityFeedbackTests {

  // MARK: Internal

  @Test
  func startAnnouncing_announcesImmediatelyAndRepeats() async {
    let recorder = AnnouncementRecorder()
    let sut = WalletPairingAccessibilityFeedback(announcementInterval: .milliseconds(1)) { recorder.record($0) }

    sut.startAnnouncing(messageFixture)
    await recorder.waitForMessages(count: 3)
    sut.stopAnnouncing()

    #expect(recorder.messages.first == messageFixture)
    #expect(recorder.messages.count >= 3)
  }

  @Test
  func startAnnouncing_whileAlreadyAnnouncing_replacesTheAnnouncement() async {
    let recorder = AnnouncementRecorder()
    let sut = WalletPairingAccessibilityFeedback(announcementInterval: .milliseconds(1)) { recorder.record($0) }

    sut.startAnnouncing(messageFixture)
    await recorder.waitForMessages(count: 2)

    sut.startAnnouncing(replacementMessageFixture)
    let countAfterReplacement = recorder.messages.count
    await recorder.waitForMessages(count: countAfterReplacement + 3)
    sut.stopAnnouncing()

    #expect(recorder.messages[countAfterReplacement...].allSatisfy { $0 == replacementMessageFixture })
  }

  @Test
  func stopAnnouncing_stopsRepeatingTheAnnouncement() async {
    let recorder = AnnouncementRecorder()
    let sut = WalletPairingAccessibilityFeedback(announcementInterval: .milliseconds(1)) { recorder.record($0) }

    sut.startAnnouncing(messageFixture)
    await recorder.waitForMessages(count: 1)
    sut.stopAnnouncing()
    let announcementCountWhenStopped = recorder.messages.count

    try? await Task.sleep(for: .milliseconds(50))

    #expect(recorder.messages.count == announcementCountWhenStopped)
  }

  // MARK: Private

  private let messageFixture = "Fetching device, please wait."
  private let replacementMessageFixture = "Device could not be fetched."

}

// MARK: - AnnouncementRecorder

@MainActor
private final class AnnouncementRecorder {

  // MARK: Internal

  private(set) var messages = [String]()

  func record(_ message: String) {
    messages.append(message)
    waiters.removeAll { waiter in
      guard messages.count >= waiter.count else { return false }
      waiter.continuation.resume()
      return true
    }
  }

  func waitForMessages(count: Int) async {
    guard messages.count < count else { return }
    await withCheckedContinuation { continuation in
      waiters.append((count, continuation))
    }
  }

  // MARK: Private

  private var waiters = [(count: Int, continuation: CheckedContinuation<Void, Never>)]()

}
