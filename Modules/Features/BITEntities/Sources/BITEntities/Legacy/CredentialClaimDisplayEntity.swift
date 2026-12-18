import Foundation
import RealmSwift

// MARK: - CredentialClaimDisplayEntity

class CredentialClaimDisplayEntity: Object {
  @Persisted(primaryKey: true) var id: UUID
  @Persisted var locale: String
  @Persisted var name: String?
  @Persisted var value: String?
}
