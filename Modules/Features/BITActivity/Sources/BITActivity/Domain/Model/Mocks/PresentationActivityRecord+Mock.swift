#if DEBUG
import BITCredentialShared
import Foundation

extension PresentationActivityRecord {
  public struct Mock {
    public static let `default` = create()

    public static func create(
      type: ActivityType = .presentationAccepted,
      requestObject: Data? = Data("request".utf8),
      presentedItemId: UUID? = UUID(),
      status: CredentialStatus = .valid)
      -> PresentationActivityRecord
    {
      PresentationActivityRecord(
        id: UUID(),
        type: type,
        createdAt: Date(timeIntervalSinceReferenceDate: 2),
        verifierDid: "did:example:verifier",
        requestObject: requestObject,
        presentedItemId: presentedItemId,
        status: status,
        issuerDid: "did:example:issuer",
        complianceStatement: Data("statement".utf8))
    }
  }
}
#endif
