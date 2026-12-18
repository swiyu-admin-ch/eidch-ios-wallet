import BITCore
import BITCredentialShared
import Foundation
import Testing
@testable import BITCredential
@testable import BITOpenID

struct StoredIssuerMetadataTests {

  @Test
  func decode_signedMetadata_returnsTheMetadata() throws {
    let media = try CredentialMedia.mock(CredentialIssuerMetadata.Mock.jws(from: CredentialIssuerMetadata.Mock.sampleData), mimeType: MimeType.jwt.rawValue)

    let metadata = StoredIssuerMetadata.decode(media)

    #expect(metadata?.credentialIssuer == CredentialIssuerMetadata.Mock.sample.credentialIssuer)
  }

  @Test
  func decode_jwtPayloadJson_returnsTheMetadata() throws {
    let media = try CredentialMedia.mock(CredentialIssuerMetadata.Mock.jwtPayload(from: CredentialIssuerMetadata.Mock.sampleData), mimeType: MimeType.json.rawValue)

    let metadata = StoredIssuerMetadata.decode(media)

    #expect(metadata?.credentialIssuer == CredentialIssuerMetadata.Mock.sample.credentialIssuer)
  }

  @Test
  func decode_metadataJsonWithoutJwtClaims_returnsTheMetadata() {
    let media = CredentialMedia.mock(CredentialIssuerMetadata.Mock.sampleData, mimeType: MimeType.json.rawValue)

    let metadata = StoredIssuerMetadata.decode(media)

    #expect(metadata?.credentialIssuer == CredentialIssuerMetadata.Mock.sample.credentialIssuer)
  }

  @Test
  func decode_garbage_returnsNil() {
    let media = CredentialMedia.mock(Data("not metadata".utf8), mimeType: MimeType.jwt.rawValue)

    #expect(StoredIssuerMetadata.decode(media) == nil)
  }
}
