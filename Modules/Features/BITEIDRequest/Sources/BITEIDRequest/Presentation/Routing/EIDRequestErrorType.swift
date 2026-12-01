import BITAVWrapper
import BITCore
import BITL10n
import BITTheming
import Foundation
import UIKit


public enum EIDRequestErrorType: Hashable {
  case retry(AppErrorEvent, NavigatorAction)
  case clientAttestation(AppErrorEvent)
  case keyAttestation(AppErrorEvent)
  case attestationService(AppErrorEvent)
  case invalidPairingCount(AppErrorEvent, NavigatorAction)
  case critical(AVBeamError)
  case error(AVBeamError, NavigatorAction)
  case nfcScanFailed(AppErrorEvent, NavigatorAction)
  case nfcScanAttemptsExhausted(AppErrorEvent, NavigatorAction)
  case close(action: NavigatorAction, error: AppErrorEvent)
  case submitFailed(AppErrorEvent)
  case wrongDocument(AppErrorEvent)
  case pushPermission(AppErrorEvent, retryAction: NavigatorAction, skipAction: NavigatorAction)
}

extension EIDRequestErrorType {
  static func avBeam(_ error: AVBeamError, retryAction: @escaping NavigatorAction) -> EIDRequestErrorType {
    switch error.errorType {
    case .critical: .critical(error)
    case .error,
         .warning: .error(error, retryAction)
    }
  }
}

// MARK: Hashable

extension EIDRequestErrorType {
  public static func == (lhs: EIDRequestErrorType, rhs: EIDRequestErrorType) -> Bool {
    switch (lhs, rhs) {
    case (.close(_, let lhsError), .close(_, let rhsError)),
         (.retry(let lhsError, _), .retry(let rhsError, _)):
      lhsError == rhsError
    case (.critical(let lhsError), .critical(let rhsError)),
         (.error(let lhsError, _), .error(let rhsError, _)):
      lhsError == rhsError
    case (.attestationService, .attestationService),
         (.clientAttestation, .clientAttestation),
         (.invalidPairingCount, .invalidPairingCount),
         (.keyAttestation, .keyAttestation),
         (.nfcScanAttemptsExhausted, .nfcScanAttemptsExhausted),
         (.nfcScanFailed, .nfcScanFailed),
         (.pushPermission, .pushPermission),
         (.submitFailed, .submitFailed),
         (.wrongDocument, .wrongDocument):
      true
    default:
      false
    }
  }

  public func hash(into hasher: inout Hasher) {
    switch self {
    case .retry(let error, _):
      hasher.combine("retry")
      hasher.combine(error)
    case .close(_, let error):
      hasher.combine("close")
      hasher.combine(error)
    case .critical(let error):
      hasher.combine("critical")
      hasher.combine(error)
    case .error(let error, _):
      hasher.combine("error")
      hasher.combine(error)
    case .attestationService:
      hasher.combine("attestationService")
    case .clientAttestation:
      hasher.combine("clientAttestation")
    case .invalidPairingCount:
      hasher.combine("invalidPairingCount")
    case .keyAttestation:
      hasher.combine("keyAttestation")
    case .nfcScanAttemptsExhausted:
      hasher.combine("nfcScanAttemptsExhausted")
    case .nfcScanFailed:
      hasher.combine("nfcScanFailed")
    case .pushPermission:
      hasher.combine("pushPermission")
    case .submitFailed:
      hasher.combine("submitFailed")
    case .wrongDocument:
      hasher.combine("wrongDocument")
    }
  }
}
