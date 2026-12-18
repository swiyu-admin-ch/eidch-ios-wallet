import Foundation
import RealmSwift

// MARK: - RawCredentialDataEntity

class RawCredentialDataEntity: Object, ContentHashedEntity {

  @Persisted(primaryKey: true) var contentHash: String
  @Persisted var rawOIDMetadata: Data?
  @Persisted var rawOcaBundle: Data?
  @Persisted var rawVcSchema: Data?
}
