import Foundation
import RealmSwift

public class ActivityBundleItemEntity: EmbeddedObject {

  public enum CredentialStatus: String, PersistableEnum, Sendable {
    case valid
    case revoked
    case suspended
    case expired
    case businessExpired
    case notYetValid
    case unsupported
    case unknown
  }

  @Persisted public var payload: Data?
  @Persisted public var statusListState: CredentialStatus
}
