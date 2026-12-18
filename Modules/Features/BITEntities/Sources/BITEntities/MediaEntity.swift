import Foundation
import RealmSwift

public class MediaEntity: Object {

  public enum MediaType: String, PersistableEnum, Sendable {
    case ocaBundle
    case issuerMetadata
    case jsonSchema
    case nonComplianceTrustListStatement
    case authorizationRequest = "requestObject"
    case identityTrustStatement
    case credentialJson
    case image
  }

  @Persisted(primaryKey: true) public internal(set) var contentHash: String
  @Persisted public internal(set) var type: MediaType
  @Persisted public internal(set) var mimeType: String?
  @Persisted public internal(set) var data: Data
  @Persisted public internal(set) var createdAt: Date

  @Persisted(originProperty: "media")
  public var batches: LinkingObjects<BatchEntity>

  @Persisted(originProperty: "media")
  public var activities: LinkingObjects<CredentialActivityEntity>

  @Persisted(originProperty: "media")
  public var presentations: LinkingObjects<PresentationEntity>
}
