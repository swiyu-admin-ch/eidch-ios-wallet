import BITCore
import BITCredentialShared
import BITJWT
import BITOpenID
import Foundation

enum IssuerEntityNames {
  static func from(mimeType: String?, data: Data) -> [String: String]? {
    switch mimeType {
    case MimeType.jwt.rawValue:
      (try? JWSDecoder().decode(IdentityTrustStatementJWT.self, from: data))?.payload.entityNames.getAllDisplays()
    default:
      nil
    }
  }

  static func from(_ metadata: CredentialIssuerMetadata) -> [String: String]? {
    metadata.identityTrustStatement?.payload.entityNames.getAllDisplays()
  }
}
