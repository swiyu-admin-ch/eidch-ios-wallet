import Foundation
import RealmSwift

// MARK: - CredentialClaimClusterEntity

class CredentialClaimClusterEntity: Object {
  @Persisted(primaryKey: true) var id: UUID
  @Persisted var path = "[]"
  @Persisted var order: Int16
  @Persisted var isSensitive: Bool
  @Persisted var claims: List<CredentialClaimEntity>
  @Persisted var childClusters: List<CredentialClaimClusterEntity>
  @Persisted var displays = List<CredentialClaimClusterDisplayEntity>()
}
