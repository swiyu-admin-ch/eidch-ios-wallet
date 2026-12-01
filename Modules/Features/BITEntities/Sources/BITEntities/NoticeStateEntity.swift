import Foundation
import RealmSwift

public class NoticeStateEntity: Object {

  @Persisted(primaryKey: true) public var id: String
  @Persisted public var show: Bool
}
