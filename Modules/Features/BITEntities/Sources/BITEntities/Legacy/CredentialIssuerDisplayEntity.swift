import Foundation
import RealmSwift

class CredentialIssuerDisplayEntity: Object {

  @Persisted(primaryKey: true) var id: UUID
  @Persisted var locale: String?
  @Persisted var name: String?
  @Persisted var imageHash: String?
  @Persisted var image: Data?
  @Persisted var imageAltText: String?

  @Persisted(originProperty: "issuerDisplays")
  var rendering: LinkingObjects<CredentialRenderingEntity>
}
