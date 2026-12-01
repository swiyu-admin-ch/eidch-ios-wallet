import AVFoundation
import BITCore
import BITQRCode
import BITTheming
import FactoryKit
import NavigatorUI

// MARK: - CameraViewModel

@MainActor
@Observable
public class CameraViewModel: ViewModel, Vibrating {

  // MARK: Lifecycle

  public override init() {
    super.init()
  }

  isolated deinit {
    cameraManager.stop()
    resetCurrentUrlTask?.cancel()
    openLoadingScreenTask?.cancel()
  }

  // MARK: Public

  @ObservationIgnored public var cameraManager = CameraManager()
  public var destination: InvitationDestinations?

  public var currentError: Error? {
    error
  }

  public func onAppear() async {
    guard state == .stopped, cameraPermissionStatus == .authorized else { return }
    startScanning()

    guard await (try? getCredentialsCountUseCase() == 0) ?? true, isScanning else { return }
    notificationState = .tip
  }

  public func onCameraPermissionChange(_ permission: AVAuthorizationStatus) async {
    cameraPermissionStatus = permission
    guard permission == .authorized else {
      stopScanning()
      return
    }
    await onAppear()
  }

  public func stopScanning() {
    openLoadingScreenTask?.cancel()
    state = .stopped
  }

  // MARK: Internal

  enum NotificationState: Equatable {
    case tip, failure(error: Error)

    static func == (lhs: Self, rhs: Self) -> Bool {
      switch (lhs, rhs) {
      case (.tip, .tip):
        true
      case (.failure(let lhsError), .failure(let rhsError)):
        lhsError.localizedDescription == rhsError.localizedDescription
      default:
        false
      }
    }
  }

  var notificationState: NotificationState?

  private(set) var error: Error?
  private(set) var errorCode: String?

  var isScanning: Bool {
    state == .scanning
  }

  var isLoading: Bool {
    if case .detected = state { return true }
    return false
  }

  var isTorchEnabled = false {
    didSet {
      isTorchEnabled ? cameraManager.flashlight.turnOn() : cameraManager.flashlight.turnOff()
    }
  }

  var state = State.stopped {
    didSet {
      switch state {
      case .scanning:
        setCameraRunning(true)
        if oldValue != .scanning {
          accessibilityFeedback.announceCameraDidStartRunning()
        }
      case .detected:
        accessibilityFeedback.announceQRCodeDetected()
      case .completed:
        setCameraRunning(false)
      case .stopped:
        setCameraRunning(false)
        if !oldValue.hasDetectedCode {
          accessibilityFeedback.announceCameraDidStopRunning()
        }
      }
    }
  }

  func onCodeDetected(_ urlString: String) async {
    guard isScanning, urlString != currentUrl, let url = URL(string: urlString) else { return }

    currentUrl = urlString
    error = nil
    errorCode = nil
    notificationState = nil

    do {
      _ = try parseInvitationUseCase(url: url)
      vibrate(.success)
      state = .detected(url)
      await openLoadingScreen(for: url)
    } catch {
      resetCurrentUrl()
      handleError(error)
    }
  }

  // MARK: Private

  @ObservationIgnored private var resetCurrentUrlTask: Task<Void, Never>?
  @ObservationIgnored private var openLoadingScreenTask: Task<Void, Never>?
  private var currentUrl: String?
  private var cameraPermissionStatus = AVAuthorizationStatus.notDetermined

  @ObservationIgnored @Injected(\.parseInvitationUseCase) private var parseInvitationUseCase
  @ObservationIgnored @Injected(\.getCredentialsCountUseCase) private var getCredentialsCountUseCase
  @ObservationIgnored @Injected(\.accessibilityFeedback) private var accessibilityFeedback
  @ObservationIgnored @Injected(\.repeatedCodeIgnoreInterval) private var repeatedCodeIgnoreInterval
  @ObservationIgnored @Injected(\.scannerDelay) private var scannerDelay

  private func resetCurrentUrl() {
    resetCurrentUrlTask?.cancel()
    guard let url = currentUrl else { return }
    resetCurrentUrlTask = Task { [weak self, delay = repeatedCodeIgnoreInterval] in
      try? await Task.sleep(for: delay)
      guard let self, !Task.isCancelled, currentUrl == url else { return }
      currentUrl = nil
    }
  }

  private func openLoadingScreen(for url: URL) async {
    let task = Task { [weak self, delay = scannerDelay] in
      try? await Task.sleep(for: delay)
      guard let self, !Task.isCancelled else { return }
      state = .completed(url)
      destination = .loading(url, origin: .scan)
    }
    openLoadingScreenTask = task
    await task.value
  }

  private func setCameraRunning(_ shouldRun: Bool) {
    if shouldRun {
      guard cameraPermissionStatus == .authorized else { return }
      if !cameraManager.session.isRunning {
        try? cameraManager.configure()
      }
      cameraManager.start()
    } else {
      isTorchEnabled = false
      cameraManager.stop()
    }
  }

  private func handleError(_ error: Error) {
    if error as? ProcessInvitationUseCaseError == .wrongScheme {
      errorCode = nil
    } else {
      errorCode = "\n(\(log(error).displayCode))"
    }

    let invalidQRCode = InvitationError.invalidQRCode(error)
    self.error = invalidQRCode
    vibrate(.error)
    notificationState = .failure(error: invalidQRCode)
    state = cameraPermissionStatus == .authorized ? .scanning : .stopped
  }
}

extension CameraViewModel {

  public func didMoveFocusArea(to object: AVMetadataMachineReadableCodeObject) {
    guard isScanning, let urlString = object.stringValue else { return }
    Task { await onCodeDetected(urlString) }
  }
}

// MARK: - Navigation || User actions

extension CameraViewModel {
  func startScanning() {
    error = nil
    errorCode = nil
    notificationState = nil
    destination = nil
    resetCurrentUrl()
    state = cameraPermissionStatus == .authorized ? .scanning : .stopped
  }

  func closeTipView() {
    notificationState = nil
  }

  func toggleTorch() {
    isTorchEnabled.toggle()
  }
}

// MARK: CameraViewModel.State

extension CameraViewModel {
  enum State: Equatable {
    case stopped
    case scanning
    case detected(URL)
    case completed(URL)

    var hasDetectedCode: Bool {
      switch self {
      case .completed,
           .detected:
        true
      case .scanning,
           .stopped:
        false
      }
    }
  }
}
