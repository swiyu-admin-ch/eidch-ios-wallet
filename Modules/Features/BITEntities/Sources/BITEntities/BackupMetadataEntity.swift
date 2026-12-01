import Foundation
import RealmSwift

public class BackupMetadataEntity: Object {

  @Persisted(primaryKey: true) public var id = UUID()
  @Persisted public var recoveryKey: String?
  @Persisted public var lastCreatedAt: Date?
}
