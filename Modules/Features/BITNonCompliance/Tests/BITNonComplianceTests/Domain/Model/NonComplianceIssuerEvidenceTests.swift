import BITCore
import Foundation
import Testing
@testable import BITCredentialShared
@testable import BITNonCompliance

struct NonComplianceIssuerEvidenceTests {

  @Test
  func init_mapsTheIssuanceMediaToText() {
    var credential = VerifiableCredential.Mock.sample
    credential.media = [
      CredentialMedia(kind: .issuerMetadata, mimeType: MimeType.jwt.rawValue, data: Data("header.payload.signature".utf8)),
      CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data(#"{"oca":true}"#.utf8)),
    ]

    let evidence = NonComplianceIssuerEvidence(credential: credential)

    #expect(evidence.issuerDid == credential.issuer)
    #expect(evidence.issuerUrl == credential.issuerUrl.absoluteString)
    #expect(evidence.signedMetadataJwt == "header.payload.signature")
    #expect(evidence.ocaBundle == #"{"oca":true}"#)
    #expect(evidence.issuedCredential == credential.bundleItems.first.flatMap { String(data: $0.payload, encoding: .utf8) })
  }

  @Test
  func init_jsonLabeledMetadata_leavesTheSignedMetadataAbsent() {
    var credential = VerifiableCredential.Mock.sample
    credential.media = [
      CredentialMedia(kind: .issuerMetadata, mimeType: MimeType.json.rawValue, data: Data(#"{"credential_issuer":"https://issuer"}"#.utf8)),
      CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data(#"{"oca":true}"#.utf8)),
    ]

    let evidence = NonComplianceIssuerEvidence(credential: credential)

    #expect(evidence.signedMetadataJwt == nil)
    #expect(evidence.ocaBundle == #"{"oca":true}"#)
  }

  @Test
  func init_noMedia_leavesTheIssuanceEvidenceAbsent() {
    var credential = VerifiableCredential.Mock.sample
    credential.media = []

    let evidence = NonComplianceIssuerEvidence(credential: credential)

    #expect(evidence.signedMetadataJwt == nil)
    #expect(evidence.ocaBundle == nil)
  }
}
