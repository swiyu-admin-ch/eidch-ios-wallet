import BITCore
import Foundation

// MARK: - CredentialFormat

/// Represents the credential formats supported according to the OpenID for Verifiable Credential Issuance specification.
///
/// - `vcSdJwt`: Represents a Verifiable Credential in SD-JWT-based Verifiable Credentials (SD-JWT VC) format
public enum CredentialFormat: String, Codable, Sendable {
  case vcSdJwt = "vc+sd-jwt"
  case dcSdJwt = "dc+sd-jwt"
}

// MARK: - CredentialFormatError

public enum CredentialFormatError: String, AppError {
  case formatNotSupported = "CF000"

  public var failureReason: String? {
    switch self {
    case .formatNotSupported: "Credential format is currently not supported"
    }
  }
}
