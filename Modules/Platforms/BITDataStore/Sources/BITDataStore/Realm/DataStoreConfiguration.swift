import FactoryKit
import Foundation
import RealmSwift
import Spyable

// MARK: - DataStoreConfigurationManagerProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol DataStoreConfigurationManagerProtocol: Sendable {

  var configuration: Realm.Configuration { get }

  func setEncryption(key: Data)

}

// MARK: - DataStoreConfiguration

final class DataStoreConfiguration: DataStoreConfigurationManagerProtocol, @unchecked Sendable {

  // MARK: Lifecycle

  init(configuration: Realm.Configuration = Container.shared.realmDataStoreConfiguration()) {
    self.configuration = configuration

    if let url = configuration.fileURL {
      excludeFileFromBackup(at: url)
    }
  }

  // MARK: Internal

  private(set) var configuration: Realm.Configuration

  func setEncryption(key: Data) {
    var configuration = Container.shared.realmDataStoreConfiguration()
    configuration.encryptionKey = key
    self.configuration = configuration
    Container.shared.realmDataStoreConfiguration.register { [configuration] in configuration }
  }

  func excludeFileFromBackup(at url: URL) {
    var url = url
    var resourceValues = URLResourceValues()
    resourceValues.isExcludedFromBackup = true
    try? url.setResourceValues(resourceValues)
  }

}
