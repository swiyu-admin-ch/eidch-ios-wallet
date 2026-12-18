import BITCore
import BITEntities
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITAnalytics
@testable import BITBackup

@MainActor
@Suite(.serialized, .container)
struct BackupRepositoryTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())

    Container.shared.currentDate.register { Self.dateMock }
    let analytics = AnalyticsProtocolSpy()
    Container.shared.analytics.register { analytics }
    self.analytics = analytics
    repository = Container.shared.backupRepository()
  }

  // MARK: Internal

  @Test
  func getRecoveryKey_noBackup_creates() throws {
    let key = try repository.getRecoveryKey()

    let entity = try #require(realm.objects(BackupMetadataEntity.self).first)

    #expect(entity.recoveryKey == key)
    #expect(entity.lastCreatedAt == nil)
    #expect(realm.objects(BackupMetadataEntity.self).count == 1)
  }

  @Test
  func getRecoveryKey_existingKey_returnsKey() throws {
    _ = try BackupMetadataEntity.Mock.create(recoveryKey: Self.recoveryKeyMock, lastCreatedAt: Self.dateMock)

    let key = try repository.getRecoveryKey()

    #expect(key == Self.recoveryKeyMock)
  }

  @Test
  func getRecoveryKey_existingBackupWithoutKey_creates() throws {
    let entity = try BackupMetadataEntity.Mock.create(recoveryKey: nil, lastCreatedAt: Self.dateMock)
    let id = entity.id

    let key = try repository.getRecoveryKey()

    #expect(entity.recoveryKey == key)
    #expect(entity.id == id)
    #expect(realm.objects(BackupMetadataEntity.self).count == 1)
  }

  @Test
  func rotateRecoveryKey_rotates() throws {
    let existingEntity = try BackupMetadataEntity.Mock.create(recoveryKey: Self.recoveryKeyMock, lastCreatedAt: Self.dateMock)
    let id = existingEntity.id

    let key = try repository.rotateRecoveryKey()

    let entity = try #require(realm.objects(BackupMetadataEntity.self).first)

    #expect(key != Self.recoveryKeyMock)
    #expect(entity.recoveryKey == key)
    #expect(entity.id == id)
    #expect(realm.objects(BackupMetadataEntity.self).count == 1)
  }

  @Test
  func getLastCreatedAt_noBackup_returnsNil() throws {
    let lastCreatedAt = try repository.getLastCreatedAt()

    #expect(lastCreatedAt == nil)
    #expect(analytics.logEventCallsCount == 0)
  }

  @Test
  func getLastCreatedAt_withBackup_returnsTimestamp() throws {
    let expectedDate = Self.dateMock
    _ = try BackupMetadataEntity.Mock.create(recoveryKey: Self.recoveryKeyMock, lastCreatedAt: expectedDate)

    let lastCreatedAt = try repository.getLastCreatedAt()

    #expect(lastCreatedAt == expectedDate)
    #expect(analytics.logEventCallsCount == 0)
  }

  @Test
  func getLastCreatedAt_multipleBackups_logsAnalyticsEvent() throws {
    _ = try BackupMetadataEntity.Mock.create(lastCreatedAt: Self.dateMock)
    _ = try BackupMetadataEntity.Mock.create(lastCreatedAt: Self.dateMock.addingTimeInterval(60))
    let expectedDate = realm.objects(BackupMetadataEntity.self).first?.lastCreatedAt

    let lastCreatedAt = try repository.getLastCreatedAt()

    #expect(lastCreatedAt == expectedDate)
    #expect(analytics.logEventCallsCount == 1)
    #expect(analytics.logEventReceivedEvent as? BackupRepository.AnalyticsEvent == .multipleBackupMetadataEntitiesFound)
  }

  @Test
  func updateLastCreatedAt_noBackup_createsBackup() throws {
    try repository.updateLastCreatedAt()

    let entity = try #require(realm.objects(BackupMetadataEntity.self).first)

    #expect(entity.lastCreatedAt == Self.dateMock)
  }

  @Test
  func updateLastCreatedAt_existingBackup_updatesBackup() throws {
    let existingEntity = try BackupMetadataEntity.Mock.create(recoveryKey: Self.recoveryKeyMock, lastCreatedAt: Self.dateMock.addingTimeInterval(-60))
    let id = existingEntity.id

    try repository.updateLastCreatedAt()

    let entity = try #require(realm.objects(BackupMetadataEntity.self).first)

    #expect(entity.lastCreatedAt == Self.dateMock)
    #expect(entity.id == id)
    #expect(realm.objects(BackupMetadataEntity.self).count == 1)
  }

  @Test
  func updateLastCreatedAt_existingBackupWithoutTimestamp_updatesBackup() throws {
    let existingEntity = try BackupMetadataEntity.Mock.create(recoveryKey: Self.recoveryKeyMock, lastCreatedAt: nil)
    let id = existingEntity.id

    try repository.updateLastCreatedAt()

    let entity = try #require(realm.objects(BackupMetadataEntity.self).first)

    #expect(entity.lastCreatedAt == Self.dateMock)
    #expect(entity.id == id)
    #expect(realm.objects(BackupMetadataEntity.self).count == 1)
  }

  @Test
  func updateLastCreatedAt_repositoryThrows_throws() {
    Container.shared.realmDataStoreConfiguration.register {
      Realm.Configuration(fileURL: FileManager.default.temporaryDirectory)
    }

    #expect {
      try repository.updateLastCreatedAt()
    } throws: { error in
      guard case BackupError.metadataUpdateFailed = error else { return false }
      return true
    }
  }

  // MARK: Private

  private static let recoveryKeyMock = "01234567-89AB-4CDE-8F01-23456789ABCD"
  private static let dateMock = Date(timeIntervalSince1970: 1_750_000_000)

  private let realm: Realm
  private let analytics: AnalyticsProtocolSpy
  private let repository: BackupRepositoryProtocol

}
