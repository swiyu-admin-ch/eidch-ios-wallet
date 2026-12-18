import BITAnyCredentialFormat
import BITCore
import BITCredentialShared
import BITJWT
import BITOpenID
import Foundation

extension CredentialMedia {
  static func identityTrustStatementMedia(_ statement: JWS<IdentityTrustStatementJWT>) -> CredentialMedia {
    CredentialMedia(kind: .identityTrustStatement, mimeType: MimeType.jwt.rawValue, data: Data(statement.rawJWS.utf8))
  }
}
