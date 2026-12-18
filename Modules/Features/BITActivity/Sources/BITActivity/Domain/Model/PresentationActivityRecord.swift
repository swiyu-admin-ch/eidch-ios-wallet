import BITCredentialShared
import Foundation

public struct PresentationActivityRecord: Identifiable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(
    id: UUID,
    type: ActivityType,
    createdAt: Date,
    verifierDid: String,
    requestObject: Data?,
    presentedItemId: UUID?,
    status: CredentialStatus,
    issuerDid: String?,
    complianceStatement: Data?)
  {
    self.id = id
    self.type = type
    self.createdAt = createdAt
    self.verifierDid = verifierDid
    self.requestObject = requestObject
    self.presentedItemId = presentedItemId
    self.status = status
    self.issuerDid = issuerDid
    self.complianceStatement = complianceStatement
  }

  // MARK: Public

  public let id: UUID
  public let type: ActivityType
  public let createdAt: Date
  public let verifierDid: String
  public let requestObject: Data?
  public let presentedItemId: UUID?
  public let status: CredentialStatus
  public let issuerDid: String?
  public let complianceStatement: Data?
}
