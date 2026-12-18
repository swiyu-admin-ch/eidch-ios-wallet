import BITCore
import BITCredentialShared
import BITJWT
import BITOpenID
import Foundation

enum StoredIssuerMetadata {
  static func decode(_ media: CredentialMedia) -> CredentialIssuerMetadata? {
    decode(mimeType: media.mimeType, data: media.data)
  }

  static func decode(mimeType: String?, data: Data) -> CredentialIssuerMetadata? {
    if mimeType == MimeType.jwt.rawValue {
      return (try? JWSDecoder().decode(CredentialIssuerMetadataJWT.self, from: data))?.payload.credentialIssuerMetadata
    }

    return try? JSONDecoder(dateDecodingStrategy: .secondsSince1970).decode(CredentialIssuerMetadata.self, from: data)
  }
}
