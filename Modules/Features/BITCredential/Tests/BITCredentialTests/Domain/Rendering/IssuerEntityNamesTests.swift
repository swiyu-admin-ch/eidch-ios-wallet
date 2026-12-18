import BITCore
import FactoryTesting
import Foundation
import Testing
@testable import BITCredential
@testable import BITOpenID

@Suite(.container)
struct IssuerEntityNamesTests {

  @Test
  func from_tp2Jws_returnsTheEntityNames() {
    let names = IssuerEntityNames.from(mimeType: MimeType.jwt.rawValue, data: Data(IdentityTrustStatementJWT.Mock.entityNamesJws.utf8))

    #expect(names == IdentityTrustStatementJWT.Mock.entityNames)
  }

  @Test
  func from_unknownMimeType_returnsNil() {
    let names = IssuerEntityNames.from(mimeType: MimeType.json.rawValue, data: Data(IdentityTrustStatementJWT.Mock.entityNamesJws.utf8))

    #expect(names == nil)
  }

  @Test
  func from_metadata_returnsTheEmbeddedStatementNames() {
    let metadata = CredentialIssuerMetadata.Mock.simpleSample.changing(\.identityTrustStatement, to: IdentityTrustStatementJWT.Mock.validSample)

    #expect(IssuerEntityNames.from(metadata) == IdentityTrustStatementJWT.Mock.entityNames)
  }
}
