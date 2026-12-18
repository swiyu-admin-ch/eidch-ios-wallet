import Foundation
import RealmSwift

// MARK: - CredentialClaimEntity

class CredentialClaimEntity: Object {

  @Persisted(primaryKey: true) var id: UUID
  @Persisted var path: String
  @Persisted var value: String?
  @Persisted var valueType: String
  @Persisted var valueDisplayInfo: String?
  @Persisted var order: Int16
  @Persisted var isSensitive: Bool
  @Persisted var displays = List<CredentialClaimDisplayEntity>()
}
