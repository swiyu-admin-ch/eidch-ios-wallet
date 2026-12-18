import Foundation
import RealmSwift

// MARK: - CredentialRenderingEntity

class CredentialRenderingEntity: Object, ContentHashedEntity {

  @Persisted(primaryKey: true) var contentHash: String
  @Persisted var createdAt = Date()

  @Persisted var displays = List<CredentialDisplayEntity>()
  @Persisted var issuerDisplays = List<CredentialIssuerDisplayEntity>()
  @Persisted var clusters = List<CredentialClaimClusterEntity>()
}
