import BITAnyCredentialFormat
import BITCore
import BITCredentialShared
import Foundation

// MARK: - CredentialMedia + CredentialJson

extension CredentialMedia {
  static func credentialJsonMedia(for credential: AnyCredential) throws -> CredentialMedia {
    let claims = credential.getClaimsJSON(.all)
    guard JSONSerialization.isValidJSONObject(claims) else {
      throw CredentialJsonError.unserializableClaims
    }

    let data = try JSONSerialization.data(withJSONObject: claims, options: [.sortedKeys])
    return CredentialMedia(kind: .credentialJson, mimeType: MimeType.json.rawValue, data: data)
  }

  func credentialJsonClaims() throws -> JSON {
    guard let claims = try JSONSerialization.customJsonObject(with: data) as? JSON else {
      throw CredentialJsonError.unreadableClaims
    }
    return claims
  }
}

// MARK: - CredentialJsonError

enum CredentialJsonError: String, AppError {
  case unserializableClaims = "CJ000"
  case unreadableClaims = "CJ001"

  var failureReason: String? {
    switch self {
    case .unserializableClaims: "The credential claims cannot be saved as JSON"
    case .unreadableClaims: "The stored credential JSON is not a JSON object"
    }
  }
}
