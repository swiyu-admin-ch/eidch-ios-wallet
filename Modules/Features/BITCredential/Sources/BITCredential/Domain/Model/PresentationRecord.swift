import Foundation

// MARK: - PresentationRecord

public struct PresentationRecord: Equatable, Sendable {

  // MARK: Lifecycle

  public init(id: UUID = UUID(), verifierDid: String, batchItemIds: [UUID], requestObject: Data, complianceStatement: Data? = nil) {
    self.id = id
    self.verifierDid = verifierDid
    self.batchItemIds = batchItemIds
    self.requestObject = requestObject
    self.complianceStatement = complianceStatement
  }

  // MARK: Public

  public let id: UUID
  public let verifierDid: String
  public let batchItemIds: [UUID]
  public let requestObject: Data
  public let complianceStatement: Data?
}
