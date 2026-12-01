#if DEBUG
import Foundation

extension PresentationActivityEvidence {
  public struct Mock {
    public static let authorizationRequestJwt = "authorizationRequestJwt"
    public static let `default` = PresentationActivityEvidence(
      authorizationRequestJwt: authorizationRequestJwt,
      createdAt: Date(timeIntervalSinceReferenceDate: 0),
      presentedCredentialIssuerDid: "presentedCredentialIssuerDid")
  }
}
#endif
