#if DEBUG
import Foundation

extension IssuanceActivityEvidence {
  public struct Mock {
    public static let `default` = IssuanceActivityEvidence(
      issuerDid: "issuerDid",
      issuerUrl: "issuerUrl",
      createdAt: Date(timeIntervalSinceReferenceDate: 0),
      signedMetadataJwt: "signedMetadataJwt",
      ocaBundle: "ocaBundle",
      issuedCredential: "issuedCredential")
  }
}
#endif
