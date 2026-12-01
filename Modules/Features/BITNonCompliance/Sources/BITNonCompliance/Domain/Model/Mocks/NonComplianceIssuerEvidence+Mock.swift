#if DEBUG
import Foundation
@testable import BITCore

extension NonComplianceIssuerEvidence: Mockable {
  struct Mock {
    static let `default` = NonComplianceIssuerEvidence(
      issuerDid: "issuerDid",
      issuerUrl: "https://issuer.admin.ch",
      createdAt: Date(timeIntervalSinceReferenceDate: 0),
      signedMetadataJwt: "header.payload.signature",
      ocaBundle: "{\"capture_bases\":[]}",
      issuedCredential: "vc.header.payload.signature~disclosure")
  }
}
#endif
