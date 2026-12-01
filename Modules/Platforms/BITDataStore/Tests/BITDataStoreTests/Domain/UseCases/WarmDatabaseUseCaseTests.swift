import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITDataStore

// MARK: - WarmDatabaseUseCaseTests

@Suite(.container)
struct WarmDatabaseUseCaseTests {

  // MARK: Internal

  @Test
  func warm_createsTheDatabaseFileUpFront() async {
    let fileURL = Self.unusedDatabaseURL()
    defer { try? FileManager.default.removeItem(at: fileURL.deletingLastPathComponent()) }
    Container.shared.realmDataStoreConfiguration.register { Realm.Configuration(fileURL: fileURL) }
    #expect(!FileManager.default.fileExists(atPath: fileURL.path))

    let useCase = WarmDatabaseUseCase()
    await useCase()

    #expect(FileManager.default.fileExists(atPath: fileURL.path))
  }

  // MARK: Private

  private static func unusedDatabaseURL() -> URL {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    return directory.appendingPathComponent("store.realm")
  }
}
