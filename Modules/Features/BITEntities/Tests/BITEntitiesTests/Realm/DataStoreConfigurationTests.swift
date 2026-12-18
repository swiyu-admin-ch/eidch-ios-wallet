import Foundation
import RealmSwift
import Testing
@testable import BITEntities

// MARK: - DataStoreConfigurationTests

@Suite(.serialized)
struct DataStoreConfigurationTests {

  // MARK: Lifecycle

  init() throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    storeURL = directory.appendingPathComponent("store.realm")
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
  }

  // MARK: Internal

  @Test
  func init_excludesTheStoreFileFromBackup() throws {
    _ = DataStoreConfiguration(configuration: Realm.Configuration(fileURL: storeURL))

    #expect(FileManager.default.fileExists(atPath: storeURL.path))
    #expect(try isExcludedFromBackup())
  }

  @Test
  func init_excludesAnExistingStoreFileFromBackup() throws {
    _ = FileManager.default.createFile(atPath: storeURL.path, contents: nil)

    _ = DataStoreConfiguration(configuration: Realm.Configuration(fileURL: storeURL))

    #expect(try isExcludedFromBackup())
  }

  @Test
  func warmingTheStoreUp_keepsItOutOfTheBackup() throws {
    let configuration = DataStoreConfiguration(configuration: Realm.Configuration(fileURL: storeURL)).configuration

    try RealmDataStore().warmDatabase(using: configuration)

    #expect(try isExcludedFromBackup())
  }

  // MARK: Private

  private let storeURL: URL

  private func isExcludedFromBackup() throws -> Bool {
    try storeURL.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup == true
  }
}
