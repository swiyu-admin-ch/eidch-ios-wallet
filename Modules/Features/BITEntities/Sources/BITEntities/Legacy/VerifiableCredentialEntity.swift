import Foundation
import RealmSwift

class VerifiableCredentialEntity: Object {

  enum ProgressionState: String, PersistableEnum, Sendable {
    case accepted
    case unaccepted
  }

  @Persisted(primaryKey: true) var id: UUID
  @Persisted var progressionState: ProgressionState
  @Persisted var issuer: String

  @Persisted var validFrom: Date?
  @Persisted var validUntil: Date?

  @Persisted var createdAt = Date()
  @Persisted var refreshedAt: Date?
  @Persisted var lastRefreshAttemptAt: Date?

  @Persisted var bundleItems = List<BundleItemEntity>()
  @Persisted var nextPresentableBundleItemId: UUID

  @Persisted var batchData: BatchDataEntity?
}
