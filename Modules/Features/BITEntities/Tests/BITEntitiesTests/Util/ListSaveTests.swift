import FactoryKit
import RealmSwift
import XCTest
@testable import BITEntities

// MARK: - ListSaveTests

final class ListSaveTests: XCTestCase {

  // MARK: Internal

  func testReplaceWithSaved_unmanagedList_replacesContents() {
    let list = List<ListSaveTestItemEntity>()
    list.append(ListSaveTestItemEntity(id: "existing", value: "old"))

    let replacement = [
      ListSaveTestItemEntity(id: "item-1", value: "one"),
      ListSaveTestItemEntity(id: "item-2", value: "two"),
    ]

    list.replaceWithSaved(replacement, in: nil)

    XCTAssertEqual(list.count, 2)
    XCTAssertEqual(Array(list.map(\.id)), ["item-1", "item-2"])
    XCTAssertEqual(Array(list.map(\.value)), ["one", "two"])
  }

  func testReplaceWithSaved_managedList_updatesByPrimaryKey() throws {
    let realm = try makeRealm()
    let parentId = UUID().uuidString

    try realm.write {
      let parent = ListSaveTestParentEntity()
      parent.id = parentId
      parent.items.append(ListSaveTestItemEntity(id: "item-1", value: "old"))
      realm.add(parent)
    }

    try realm.write {
      let parent = try XCTUnwrap(realm.object(ofType: ListSaveTestParentEntity.self, forPrimaryKey: parentId))
      parent.items.replaceWithSaved(
        [
          ListSaveTestItemEntity(id: "item-1", value: "new"),
          ListSaveTestItemEntity(id: "item-2", value: "two"),
        ],
        in: realm)
    }

    let parent = try XCTUnwrap(realm.object(ofType: ListSaveTestParentEntity.self, forPrimaryKey: parentId))
    XCTAssertEqual(parent.items.count, 2)
    XCTAssertEqual(parent.items[0].id, "item-1")
    XCTAssertEqual(parent.items[0].value, "new")
    XCTAssertEqual(parent.items[1].id, "item-2")
    XCTAssertEqual(parent.items[1].value, "two")
    XCTAssertEqual(realm.objects(ListSaveTestItemEntity.self).count, 2)
  }

  func testSaved_inRealm_updatesAndReturnsManagedObject() throws {
    let realm = try makeRealm()

    try realm.write {
      realm.add(ListSaveTestItemEntity(id: "item-1", value: "old"))
    }

    let updated = ListSaveTestItemEntity(id: "item-1", value: "new")
    let managed = try realm.write {
      updated.saved(in: realm)
    }

    let persisted = try XCTUnwrap(realm.object(ofType: ListSaveTestItemEntity.self, forPrimaryKey: "item-1"))
    XCTAssertNotNil(managed.realm)
    XCTAssertEqual(managed.id, "item-1")
    XCTAssertEqual(managed.value, "new")
    XCTAssertEqual(persisted.value, "new")
  }

  // MARK: Private

  private func makeRealm() throws -> Realm {
    Container.shared.configureInMemoryDataStore()
    return try Realm(configuration: Container.shared.realmDataStoreConfiguration())
  }
}

// MARK: - ListSaveTestParentEntity

@objc(ListSaveTestParentEntity)
final class ListSaveTestParentEntity: Object {
  @Persisted(primaryKey: true) var id = ""
  @Persisted var items = List<ListSaveTestItemEntity>()
}

// MARK: - ListSaveTestItemEntity

@objc(ListSaveTestItemEntity)
final class ListSaveTestItemEntity: Object {

  // MARK: Lifecycle

  convenience init(id: String, value: String) {
    self.init()
    self.id = id
    self.value = value
  }

  // MARK: Internal

  @Persisted(primaryKey: true) var id = ""
  @Persisted var value = ""

}
