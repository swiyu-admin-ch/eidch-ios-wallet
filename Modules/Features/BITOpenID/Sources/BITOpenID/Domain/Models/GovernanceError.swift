import BITCore
import Foundation

public enum GovernanceError: String, AppError {
  case unverifiedActor = "unverified_actor"
  case unknownRegistry = "unknown_registry"
  case unauthorizedIssuance = "unauthorized_issuance"
  case invalidEnvironment = "invalid_environment"
  case unauthorizedVerification = "unauthorized_verification"

  // MARK: Public

  public var code: String {
    switch self {
    case .unverifiedActor: "GO400"
    case .unknownRegistry: "GO401"
    case .unauthorizedIssuance: "GO402"
    case .invalidEnvironment: "GO403"
    case .unauthorizedVerification: "GO404"
    }
  }

  public var failureReason: String? {
    switch self {
    case .unverifiedActor: "Actor is not in trust registry"
    case .unknownRegistry: "Actor DID registered in an unknown registry"
    case .unauthorizedIssuance: "Issuance of this credential type is unauthorized for this issuer"
    case .invalidEnvironment: "Trust environment is invalid"
    case .unauthorizedVerification: "Verification of this credential is unauthorized for this verifier"
    }
  }
}
