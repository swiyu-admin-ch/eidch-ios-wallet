import Foundation
import RealmSwift

public class BatchEntity: Object {

  public enum Format: String, PersistableEnum, Sendable {
    case vcSdJwt = "vc+sd-jwt"
    case dcSdJwt = "dc+sd-jwt"
  }

  public enum State: String, PersistableEnum, Sendable {
    case notYetAccepted
    case accepted
    case issuanceFailed
    case walletError
  }

  @Persisted(primaryKey: true) public var id: UUID
  @Persisted public var format: Format
  @Persisted public var validFrom: Date?
  @Persisted public var validUntil: Date?
  @Persisted public var state = State.notYetAccepted
  @Persisted public var transactionId: String?
  @Persisted public var deferredPollingInterval: Int?
  @Persisted public var createdAt = Date()

  @Persisted public var items = List<BatchItemEntity>()
  @Persisted public var media = List<MediaEntity>()

  @Persisted(originProperty: "batches")
  public var credential: LinkingObjects<CredentialEntity>
}
