import BITEntities
import Foundation

public struct PresentationActivityEvidence: Codable, Hashable, Sendable {

  // MARK: Lifecycle

  public init(
    authorizationRequestJwt: String?,
    createdAt: Date,
    presentedCredentialIssuerDid: String?)
  {
    self.authorizationRequestJwt = authorizationRequestJwt
    self.createdAt = createdAt
    self.presentedCredentialIssuerDid = presentedCredentialIssuerDid
  }

  init(_ entity: CredentialActivityEntity) {
    self.init(
      authorizationRequestJwt: entity.nonComplianceData,
      createdAt: entity.createdAt,
      presentedCredentialIssuerDid: entity.issuer)
  }

  // MARK: Public

  public let authorizationRequestJwt: String?
  public let createdAt: Date
  public let presentedCredentialIssuerDid: String?
}
