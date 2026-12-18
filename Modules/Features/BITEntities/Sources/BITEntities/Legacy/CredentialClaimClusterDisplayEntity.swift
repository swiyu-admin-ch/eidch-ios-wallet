import Foundation
import RealmSwift

// MARK: - CredentialClaimClusterDisplayEntity

class CredentialClaimClusterDisplayEntity: Object {
  @Persisted(primaryKey: true) var id: UUID
  @Persisted var locale: String
  @Persisted var name: String
}
