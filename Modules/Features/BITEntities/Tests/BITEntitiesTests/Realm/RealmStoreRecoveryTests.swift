import Foundation
import RealmSwift
import Testing
@testable import BITEntities

// MARK: - RealmStoreRecoveryTests

@Suite(.serialized)
struct RealmStoreRecoveryTests {

  // MARK: Lifecycle

  init() throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    storeURL = directory.appendingPathComponent("store.realm")
    dataStore = RealmDataStore()
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
  }

  // MARK: Internal

  @Test
  func get_withAKeyTheStoreWasNotEncryptedWith_returnsTheRecreatedStore() throws {
    try seedStore(withKey: Self.foreignKey)

    let objects = try dataStore.get(RecoveryTestObject.self, configuration: configuration(key: Self.key))

    #expect(objects.isEmpty)
    #expect(try storeURL.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup == true)
  }

  @Test
  func get_withACorruptedStoreFile_returnsTheRecreatedStore() throws {
    try Data("not a realm store".utf8).write(to: storeURL)

    let objects = try dataStore.get(RecoveryTestObject.self, configuration: configuration(key: Self.key))

    #expect(objects.isEmpty)
  }

  @Test
  func save_afterTheStoreWasRecovered_storesTheObject() throws {
    try seedStore(withKey: Self.foreignKey)
    let object = RecoveryTestObject()
    let storeConfiguration = configuration(key: Self.key)

    try dataStore.save(object, policy: .all, configuration: storeConfiguration)

    #expect(try dataStore.get(RecoveryTestObject.self, forPrimaryKey: object.id, configuration: storeConfiguration) != nil)
  }

  @Test
  func get_withTheKeyOfTheStore_returnsTheStoredObjects() throws {
    try seedStore(withKey: Self.key)

    let objects = try dataStore.get(RecoveryTestObject.self, configuration: configuration(key: Self.key))

    #expect(objects.count == 1)
  }

  @Test
  func get_withoutAKey_keepsTheEncryptedStore() throws {
    try seedStore(withKey: Self.key)

    #expect(throws: RealmDataStoreError.self) {
      try dataStore.get(RecoveryTestObject.self, configuration: configuration())
    }

    #expect(try storedObjectCount() == 1)
  }

  // MARK: Private

  private static let key = Data(repeating: 1, count: 64)
  private static let foreignKey = Data(repeating: 2, count: 64)

  private let storeURL: URL
  private let dataStore: RealmDataStore

  private func configuration(key: Data? = nil) -> Realm.Configuration {
    var configuration = Realm.Configuration(fileURL: storeURL)
    configuration.encryptionKey = key
    return configuration
  }

  private func seedStore(withKey key: Data) throws {
    try autoreleasepool {
      let realm = try Realm(configuration: configuration(key: key))
      try realm.write {
        realm.add(RecoveryTestObject())
      }
    }
  }

  private func storedObjectCount() throws -> Int {
    try autoreleasepool {
      let realm = try Realm(configuration: configuration(key: Self.key))
      return realm.objects(RecoveryTestObject.self).count
    }
  }
}

// MARK: - RecoveryTestObject

@objc(RecoveryTestObject)
private class RecoveryTestObject: Object {
  @Persisted(primaryKey: true) var id: UUID
}
