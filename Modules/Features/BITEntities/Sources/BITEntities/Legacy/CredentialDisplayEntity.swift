import BITCore
import Foundation
import RealmSwift

class CredentialDisplayEntity: Object, DisplayLocalizable {

  @Persisted(primaryKey: true) var id: UUID
  @Persisted var name: String?
  @Persisted var locale: UserLocale?
  @Persisted var logoAltText: String?
  @Persisted var logoDataHash: String?
  @Persisted var logoData: Data?
  @Persisted var summary: String?
  @Persisted var backgroundColor: String?
  @Persisted var theme: String?
  @Persisted(originProperty: "displays")
  var rendering: LinkingObjects<CredentialRenderingEntity>
}
