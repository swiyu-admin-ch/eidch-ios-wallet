#if DEBUG
import BITCredentialShared
import Foundation

extension IssuanceActivityRecord {
  public struct Mock {
    public static let `default` = create()

    public static func create(
      displayedItemId: UUID? = UUID(),
      displayedItemPayload: Data? = Data("payload".utf8),
      status: CredentialStatus = .valid,
      signedMetadataJwt: String? = "metadata")
      -> IssuanceActivityRecord
    {
      IssuanceActivityRecord(
        id: UUID(),
        createdAt: Date(timeIntervalSinceReferenceDate: 1),
        batchId: UUID(),
        displayedItemId: displayedItemId,
        displayedItemPayload: displayedItemPayload,
        status: status,
        issuerDid: "did:example:issuer",
        issuerUrl: "https://issuer.example",
        signedMetadataJwt: signedMetadataJwt,
        ocaBundle: "oca",
        complianceStatement: Data("statement".utf8))
    }
  }
}
#endif
