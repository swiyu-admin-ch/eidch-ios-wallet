import AVFoundation
import Foundation
@testable import BITQRCode

// MARK: - MockCameraManager

class MockCameraManager: CameraManager, @unchecked Sendable {

  // MARK: Lifecycle

  init() {
    super.init(session: MockCaptureSession())
  }

  // MARK: Internal

  private(set) var startCallCount = 0
  private(set) var stopCallCount = 0
  private(set) var configureCallCount = 0

  var startCalled: Bool {
    startCallCount > 0
  }

  var configureCalled: Bool {
    configureCallCount > 0
  }

  override func start() {
    startCallCount += 1
    session.startRunning()
  }

  override func stop() {
    guard session.isRunning else { return }
    stopCallCount += 1
    session.stopRunning()
  }

  override func configure() throws {
    configureCallCount += 1
  }
}

// MARK: - MockCaptureSession

private class MockCaptureSession: AVCaptureSession, @unchecked Sendable {

  // MARK: Internal

  override var isRunning: Bool {
    lock.withLock { isRunningValue }
  }

  override func startRunning() {
    lock.withLock { isRunningValue = true }
  }

  override func stopRunning() {
    lock.withLock { isRunningValue = false }
  }

  // MARK: Private

  private let lock = NSLock()
  private var isRunningValue = false
}
