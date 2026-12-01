import BITCore
import BITTheming

// MARK: - OTPErrorType

public enum OTPErrorType: Hashable {
  case clientAttestation(AppErrorEvent)
  case unavailable(AppErrorEvent)
  case tooManyAttempts(AppErrorEvent)
  case retry(AppErrorEvent, NavigatorAction)
}

// MARK: Hashable

extension OTPErrorType {
  public static func == (lhs: OTPErrorType, rhs: OTPErrorType) -> Bool {
    switch (lhs, rhs) {
    case (.retry(let lhsError, _), .retry(let rhsError, _)):
      lhsError == rhsError
    case (.clientAttestation, .clientAttestation),
         (.tooManyAttempts, .tooManyAttempts),
         (.unavailable, .unavailable):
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
    case .clientAttestation:
      hasher.combine("clientAttestation")
    case .tooManyAttempts:
      hasher.combine("tooManyAttempts")
    case .unavailable:
      hasher.combine("unavailable")
    }
  }
}
