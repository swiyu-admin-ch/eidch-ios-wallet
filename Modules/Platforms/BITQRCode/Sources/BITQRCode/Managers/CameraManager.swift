import AVFoundation
import BITCore
import Foundation

// MARK: - CameraManager

@Observable
public class CameraManager: NSObject, @unchecked Sendable {

  // MARK: Lifecycle

  public init(session: AVCaptureSession = AVCaptureSession()) {
    self.session = session
    super.init()
  }

  // MARK: Public

  public let session: AVCaptureSession

  public var flashlight = TorchManager()
  public var capturedObject: AVMetadataMachineReadableCodeObject?

  public func start() {
    metadataQueue.async { [weak self] in
      guard let self, AVCaptureDevice.authorizationStatus(for: .video) == .authorized else { return }
      qrOutput.isEnabled = true
      guard !session.isRunning else { return }
      session.startRunning()
    }
  }

  public func stop() {
    metadataQueue.async { [weak self] in
      guard let self else { return }
      qrOutput.isEnabled = false
      guard session.isRunning else { return }
      session.stopRunning()
    }
  }

  public func restart() {
    metadataQueue.async { [weak self] in
      guard let self, AVCaptureDevice.authorizationStatus(for: .video) == .authorized else { return }
      isMetadataOutputEnabled = true
      qrOutput.isEnabled = true
    }
  }

  public func configure() throws {
    try configureVideoInput()
    try configureMetadataOutput()
  }

  // MARK: Internal

  enum Constant {
    static let metadataScannerType: [AVMetadataObject.ObjectType] = [.qr]
  }

  var videoDeviceInput: AVCaptureDeviceInput?

  let metadataQueue = DispatchQueue(label: "qrreader.metadata.queue")
  let metadataOutput = AVCaptureMetadataOutput()
  var isMetadataOutputEnabled = true
  var metadataScannerType: [AVMetadataObject.ObjectType] = Constant.metadataScannerType

  // MARK: Private

  private var qrOutput = CameraQRCodeOutput()

  private func configureVideoInput() throws {
    guard let device = AVCaptureDevice.default(for: .video) else {
      session.commitConfiguration()
      throw CameraManagerError.captureDeviceNotAvailable
    }

    let videoInput = try AVCaptureDeviceInput(device: device)
    guard session.canAddInput(videoInput) else {
      session.commitConfiguration()
      throw CameraManagerError.cannotAddVideoInput
    }

    session.addInput(videoInput)
    videoDeviceInput = videoInput
  }

  private func configureMetadataOutput() throws {
    guard session.canAddOutput(metadataOutput) else { throw CameraManagerError.cannotAddMetadataOutput }
    session.addOutput(metadataOutput)

    qrOutput.delegate = self
    metadataOutput.setMetadataObjectsDelegate(qrOutput, queue: metadataQueue)
    metadataOutput.metadataObjectTypes = Constant.metadataScannerType
  }

}

// MARK: QROutputDelegate

extension CameraManager: QROutputDelegate {
  func didCapture(_ object: AVMetadataMachineReadableCodeObject) {
    capturedObject = object
  }
}

// MARK: - QROutputDelegate

protocol QROutputDelegate: AnyObject {
  func didCapture(_ object: AVMetadataMachineReadableCodeObject)
}

// MARK: - CameraQRCodeOutput

class CameraQRCodeOutput: NSObject, AVCaptureMetadataOutputObjectsDelegate, @unchecked Sendable {

  var isEnabled = true
  weak var delegate: QROutputDelegate?

  func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
    guard
      isEnabled,
      let metadataObject = metadataObjects.first,
      let object = metadataObject as? AVMetadataMachineReadableCodeObject,
      [.qr].contains(metadataObject.type)
    else { return }

    nonisolated(unsafe) let capturedObject = object
    DispatchQueue.main.async { [weak self] in
      guard let self else { return }
      delegate?.didCapture(capturedObject)
    }
  }

}

// MARK: - CameraManagerError

fileprivate enum CameraManagerError: String, AppError {
  case captureDeviceNotAvailable = "CM000"
  case cannotAddVideoInput = "CM001"
  case cannotAddMetadataOutput = "CM002"

  var failureReason: String? {
    switch self {
    case .captureDeviceNotAvailable: "AVCaptureDevice is not available"
    case .cannotAddVideoInput: "Cannot add video input to AVCaptureSession"
    case .cannotAddMetadataOutput: "Cannot add metadata output to AVCaptureSession"
    }
  }
}
