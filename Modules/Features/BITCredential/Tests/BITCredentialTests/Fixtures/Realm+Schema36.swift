import Foundation
import RealmSwift

extension Realm {

  enum Mock {
    static var schema36Store: URL? {
      Bundle.module.url(forResource: "schema36Store", withExtension: "realm")
    }

    static var schema36ExpectedContents: URL? {
      Bundle.module.url(forResource: "schema36ExpectedContents", withExtension: "json")
    }
  }
}
