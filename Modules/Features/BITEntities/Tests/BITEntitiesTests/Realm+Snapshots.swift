// swiftlint:disable force_unwrapping
import Foundation
import RealmSwift

extension Realm {

  enum Mock {
    static let version1Snapshot: URL = Bundle.module.url(forResource: "version1Snapshot", withExtension: "realm")!
    static let version4Snapshot: URL = Bundle.module.url(forResource: "version4Snapshot", withExtension: "realm")!
    static let version5Snapshot: URL = Bundle.module.url(forResource: "version5Snapshot", withExtension: "realm")!
    static let version10Snapshot: URL = Bundle.module.url(forResource: "version10Snapshot", withExtension: "realm")!
    static let version14Snapshot: URL = Bundle.module.url(forResource: "version14Snapshot", withExtension: "realm")!
    static let version16Snapshot: URL = Bundle.module.url(forResource: "version16Snapshot", withExtension: "realm")!
    static let version23Snapshot: URL = Bundle.module.url(forResource: "version23Snapshot", withExtension: "realm")!
    static let version26Snapshot: URL = Bundle.module.url(forResource: "version26Snapshot", withExtension: "realm")!
    static let version31Snapshot: URL = Bundle.module.url(forResource: "version31Snapshot", withExtension: "realm")!
    static let version36Snapshot: URL = Bundle.module.url(forResource: "version36Snapshot", withExtension: "realm")!
  }
}

// swiftlint:enable force_unwrapping
