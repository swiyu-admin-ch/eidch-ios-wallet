import BITCredentialShared
import Foundation

public struct IssuanceActivityRecord: Identifiable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(
    id: UUID,
    createdAt: Date,
    batchId: UUID,
    displayedItemId: UUID?,
    displayedItemPayload: Data?,
    status: CredentialStatus,
    issuerDid: String,
    issuerUrl: String?,
    signedMetadataJwt: String?,
    ocaBundle: String?,
    complianceStatement: Data?)
  {
    self.id = id
    self.createdAt = createdAt
    self.batchId = batchId
    self.displayedItemId = displayedItemId
    self.displayedItemPayload = displayedItemPayload
    self.status = status
    self.issuerDid = issuerDid
    self.issuerUrl = issuerUrl
    self.signedMetadataJwt = signedMetadataJwt
    self.ocaBundle = ocaBundle
    self.complianceStatement = complianceStatement
  }

  // MARK: Public

  public let id: UUID
  public let createdAt: Date
  public let batchId: UUID
  public let displayedItemId: UUID?
  public let displayedItemPayload: Data?
  public let status: CredentialStatus
  public let issuerDid: String
  public let issuerUrl: String?
  public let signedMetadataJwt: String?
  public let ocaBundle: String?
  public let complianceStatement: Data?
}
