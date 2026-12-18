import BITAnalytics
import BITCore
import BITEntities
import BITSwiyuSharedKMP
import FactoryKit
import Foundation

// MARK: - BackupRepository

class BackupRepository: BackupRepositoryProtocol, @unchecked Sendable {

  // MARK: Internal

  func getRecoveryKey() throws -> String {
    let entity = try database.get(BackupMetadataEntity.self).first.map { BackupMetadataEntity(value: $0) } ?? BackupMetadataEntity()
    if let recoveryKey = entity.recoveryKey {
      return recoveryKey
    }

    let recoveryKey = try BackupRecoveryKey.shared.generate()
    entity.recoveryKey = recoveryKey
    try database.save(entity)

    return recoveryKey
  }

  func rotateRecoveryKey() throws -> String {
    let entity = try database.get(BackupMetadataEntity.self).first.map { BackupMetadataEntity(value: $0) } ?? BackupMetadataEntity()
    let recoveryKey = try BackupRecoveryKey.shared.generate()
    entity.recoveryKey = recoveryKey
    try database.save(entity)

    return recoveryKey
  }

  func getLastCreatedAt() throws -> Date? {
    let entities = try database.get(BackupMetadataEntity.self)
    if entities.count > 1 {
      analytics.log(event: AnalyticsEvent.multipleBackupMetadataEntitiesFound)
    }

    return entities.first?.lastCreatedAt
  }

  func updateLastCreatedAt() throws {
    do {
      let entity = try database.get(BackupMetadataEntity.self).first.map { BackupMetadataEntity(value: $0) } ?? BackupMetadataEntity()
      entity.lastCreatedAt = Container.shared.currentDate()
      try database.save(entity)
    } catch {
      throw BackupError.metadataUpdateFailed(error)
    }
  }

  // MARK: Private

  @Injected(\.dataStore) private var database
  @Injected(\.analytics) private var analytics: AnalyticsProtocol
}

// MARK: BackupRepository.AnalyticsEvent

extension BackupRepository {
  enum AnalyticsEvent: AnalyticsEventProtocol {
    case multipleBackupMetadataEntitiesFound
  }
}
