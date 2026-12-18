import BITL10n
import FactoryKit
import FactoryTesting
import Testing
@testable import BITEIDRequest

// MARK: - CameraAccessibilityFeedbackTests

@Suite(.container) @MainActor
struct CameraAccessibilityFeedbackTests {

  // MARK: Internal

  @Test
  func announceCameraStatus_announcesTheStatus() {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(announce: recorder.record)

    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)

    #expect(recorder.messages == [smileShouldBeNaturalStatusFixture])
  }

  @Test
  func announceCameraStatus_announcesWithDefaultPriority() {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(announce: recorder.record)

    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)

    #expect(recorder.priorities == [false])
  }

  @Test
  func announceCameraStatus_withVoiceOverOff_doesNotAnnounce() {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(isVoiceOverRunning: false, announce: recorder.record)

    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)

    #expect(recorder.messages.isEmpty)
  }

  @Test
  func announceCameraStatus_sdkRepeatsTheSameStatus_announcesItOnce() {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(announce: recorder.record)

    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)
    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)

    #expect(recorder.messages == [smileShouldBeNaturalStatusFixture])
  }

  @Test
  func announceCameraStatus_statusChanges_announcesEachStatus() {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(announce: recorder.record)

    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)
    sut.announceCameraStatus(moveHeadLeftStatusFixture)

    #expect(recorder.messages == [smileShouldBeNaturalStatusFixture, moveHeadLeftStatusFixture])
  }

  @Test
  func announceCameraStatus_statusReturnsDuringCooldown_doesNotAnnounceItAgain() {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(announce: recorder.record)

    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)
    sut.announceCameraStatus(moveHeadLeftStatusFixture)
    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)

    #expect(recorder.messages == [smileShouldBeNaturalStatusFixture, moveHeadLeftStatusFixture])
  }

  @Test
  func announceCameraStatus_emptyStatus_doesNotAnnounce() {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(announce: recorder.record)

    sut.announceCameraStatus("")

    #expect(recorder.messages.isEmpty)
  }

  @Test
  func announceCameraDidStopRunning_announcesCameraOff() async {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(announce: recorder.record)

    await sut.announceCameraDidStopRunning(afterProcessingFinished: false)

    #expect(recorder.messages == [L10n.eidRequestCameraOffAlt])
  }

  @Test
  func announceCameraDidStopRunning_afterProcessing_announcesProcessingFinishedAndCameraOff() async {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(announce: recorder.record)

    await sut.announceCameraDidStopRunning(afterProcessingFinished: true)

    #expect(recorder.messages == ["\(L10n.tkEidRequestRecordDocumentProcessingFinishedAlt). \(L10n.eidRequestCameraOffAlt)"])
  }

  @Test
  func announceCameraStatus_afterCameraStopped_announcesTheSameStatusAgain() async {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(announce: recorder.record)
    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)

    await sut.announceCameraDidStopRunning(afterProcessingFinished: false)
    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)

    #expect(recorder.messages == [
      smileShouldBeNaturalStatusFixture,
      L10n.eidRequestCameraOffAlt,
      smileShouldBeNaturalStatusFixture,
    ])
  }

  @Test
  func announceCameraStatus_afterCooldown_announcesTheSameStatusAgain() async throws {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(cooldown: .milliseconds(1), announce: recorder.record)
    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)

    try await Task.sleep(for: .milliseconds(10))
    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)

    #expect(recorder.messages == [smileShouldBeNaturalStatusFixture, smileShouldBeNaturalStatusFixture])
  }

  @Test
  func announceCameraDidStopRunning_announcesWithHighPriority() async {
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(announce: recorder.record)

    await sut.announceCameraDidStopRunning(afterProcessingFinished: false)

    #expect(recorder.priorities == [true])
  }

  @Test
  func announceCameraDidStopRunning_withVoiceOverOff_stillResetsTheStatus() async {
    var isVoiceOverRunning = true
    let recorder = AnnouncementRecorder()
    let sut = makeSUT(isVoiceOverRunning: { isVoiceOverRunning }, announce: recorder.record)
    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)

    isVoiceOverRunning = false
    await sut.announceCameraDidStopRunning(afterProcessingFinished: false)
    isVoiceOverRunning = true
    sut.announceCameraStatus(smileShouldBeNaturalStatusFixture)

    #expect(recorder.messages == [smileShouldBeNaturalStatusFixture, smileShouldBeNaturalStatusFixture])
  }

  // MARK: Private

  private let smileShouldBeNaturalStatusFixture = "Bitte lächeln Sie natürlich."
  private let moveHeadLeftStatusFixture = "Bewegen Sie Ihren Kopf leicht nach links."

  private func makeSUT(
    isVoiceOverRunning: Bool = true,
    cooldown: Duration = .milliseconds(500),
    announce: @escaping @MainActor (String, Bool) -> Void)
    -> CameraAccessibilityFeedback
  {
    makeSUT(isVoiceOverRunning: { isVoiceOverRunning }, cooldown: cooldown, announce: announce)
  }

  private func makeSUT(
    isVoiceOverRunning: @escaping @MainActor () -> Bool,
    cooldown: Duration = .milliseconds(500),
    announce: @escaping @MainActor (String, Bool) -> Void)
    -> CameraAccessibilityFeedback
  {
    Container.shared.cameraOffDebounceDuration.register { cooldown }
    return CameraAccessibilityFeedback(isVoiceOverRunning: isVoiceOverRunning, announce: announce)
  }

}

// MARK: - AnnouncementRecorder

@MainActor
private final class AnnouncementRecorder {

  private(set) var messages = [String]()
  private(set) var priorities = [Bool]()

  func record(_ message: String, _ isHighPriority: Bool) {
    messages.append(message)
    priorities.append(isHighPriority)
  }

}
