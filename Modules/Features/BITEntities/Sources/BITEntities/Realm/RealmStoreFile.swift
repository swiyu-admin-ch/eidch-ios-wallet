import Foundation
import RealmSwift

// MARK: - RealmStoreFile

enum RealmStoreFile {

  static func createIfNeeded(_ configuration: Realm.Configuration) {
    guard let fileURL = configuration.fileURL else { return }

    try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
    guard !FileManager.default.fileExists(atPath: fileURL.path) else { return }
    _ = FileManager.default.createFile(atPath: fileURL.path, contents: nil)
  }

  static func excludeFromBackup(_ configuration: Realm.Configuration) {
    guard var fileURL = configuration.fileURL else { return }

    var resourceValues = URLResourceValues()
    resourceValues.isExcludedFromBackup = true
    try? fileURL.setResourceValues(resourceValues)
  }

}
