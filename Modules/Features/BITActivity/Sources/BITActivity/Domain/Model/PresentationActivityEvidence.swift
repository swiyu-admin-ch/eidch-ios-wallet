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

  init(_ record: PresentationActivityRecord) {
    self.init(
      authorizationRequestJwt: record.requestObject.flatMap { String(data: $0, encoding: .utf8) },
      createdAt: record.createdAt,
      presentedCredentialIssuerDid: record.issuerDid)
  }

  // MARK: Public

  public let authorizationRequestJwt: String?
  public let createdAt: Date
  public let presentedCredentialIssuerDid: String?
}
