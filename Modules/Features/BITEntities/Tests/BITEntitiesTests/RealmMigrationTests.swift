
import BITCrypto
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITCore
@testable import BITEntities

// MARK: - MigrationChecks

/// The assertions that apply to a given snapshot, so every snapshot can share one test body.
struct MigrationChecks: OptionSet, Sendable {
  let rawValue: Int

  static let credentials = MigrationChecks(rawValue: 1 << 0)
  static let keyBindings = MigrationChecks(rawValue: 1 << 2)
  static let bundleItems = MigrationChecks(rawValue: 1 << 3)
  static let verifiableCredentials = MigrationChecks(rawValue: 1 << 4)
  static let progressionState = MigrationChecks(rawValue: 1 << 5)
  static let orphanCleanup = MigrationChecks(rawValue: 1 << 6)
  static let rawCredentialData = MigrationChecks(rawValue: 1 << 11)
}

// MARK: - MigrationCase

struct MigrationCase: Sendable, CustomTestStringConvertible {

  // MARK: Lifecycle

  init(
    schemaVersion: UInt64,
    snapshot: URL,
    checks: MigrationChecks,
    orphanCleanupBaseline: DatabaseFeature = .none,
    hasDeferredCredential: Bool = false,
    hasValidUntil: Bool = true)
  {
    self.schemaVersion = schemaVersion
    self.snapshot = snapshot
    self.checks = checks
    self.orphanCleanupBaseline = orphanCleanupBaseline
    self.hasDeferredCredential = hasDeferredCredential
    self.hasValidUntil = hasValidUntil
  }

  // MARK: Internal

  /// The assertions shared by every snapshot predating the activity history.
  static let preActivityHistory: MigrationChecks = [
    .credentials, .bundleItems, .verifiableCredentials, .progressionState, .orphanCleanup,
  ]

  static let all: [MigrationCase] = [
    MigrationCase(
      schemaVersion: 1,
      snapshot: Realm.Mock.version1Snapshot,
      // first live version but no manual migrations up to next version
      checks: preActivityHistory.union(.keyBindings),
      orphanCleanupBaseline: .rawCredentialData,
      hasValidUntil: false),
    MigrationCase(
      schemaVersion: 4,
      snapshot: Realm.Mock.version4Snapshot,
      checks: preActivityHistory.union(.keyBindings),
      orphanCleanupBaseline: .cluster),
    MigrationCase(
      schemaVersion: 5,
      snapshot: Realm.Mock.version5Snapshot,
      checks: preActivityHistory.union(.keyBindings),
      orphanCleanupBaseline: .deferredCredential),
    MigrationCase(
      schemaVersion: 10,
      snapshot: Realm.Mock.version10Snapshot,
      checks: preActivityHistory,
      orphanCleanupBaseline: .deferredCredential),
    MigrationCase(
      schemaVersion: 14,
      snapshot: Realm.Mock.version14Snapshot,
      checks: [.credentials, .bundleItems, .progressionState, .orphanCleanup],
      hasDeferredCredential: true),
    MigrationCase(
      schemaVersion: 16,
      snapshot: Realm.Mock.version16Snapshot,
      checks: [.credentials, .bundleItems, .orphanCleanup],
      hasDeferredCredential: true),
    MigrationCase(
      schemaVersion: 23,
      snapshot: Realm.Mock.version23Snapshot,
      checks: [.credentials],
      hasDeferredCredential: true),
    MigrationCase(
      schemaVersion: 26,
      snapshot: Realm.Mock.version26Snapshot,
      checks: [.credentials],
      hasDeferredCredential: true),
    MigrationCase(
      schemaVersion: 31,
      snapshot: Realm.Mock.version31Snapshot,
      checks: [.rawCredentialData]),
  ]

  let schemaVersion: UInt64
  let snapshot: URL
  let checks: MigrationChecks
  let orphanCleanupBaseline: DatabaseFeature
  let hasDeferredCredential: Bool
  let hasValidUntil: Bool

  var testDescription: String {
    "from schema version \(schemaVersion)"
  }
}

// MARK: - RealmMigrationTests

@MainActor
@Suite(.container)
struct RealmMigrationTests {

  // MARK: Internal

  @Test(arguments: MigrationCase.all)
  func migrate(_ migrationCase: MigrationCase) throws {
    Container.shared.trustEnvironmentDidRegex.register { #/.*/# } // allow all to not delete anything
    let realm = try createRealm(from: migrationCase.snapshot, schemaVersion: migrationCase.schemaVersion)
    let checks = migrationCase.checks

    assertSchema38Invariants(realm)

    if checks.contains(.credentials) {
      try assertCredentials(realm, hasDeferredCredential: migrationCase.hasDeferredCredential)
    }
    if checks.contains(.rawCredentialData) {
      assertRawCredentialDataConvertedToMedia(realm)
    }
    if checks.contains(.keyBindings) {
      assertKeyBindings(realm)
    }
    if checks.contains(.bundleItems) {
      try assertBundleItemsAndDeferredKeyBindingsMigration(realm, hasDeferredCredential: migrationCase.hasDeferredCredential)
    }
    if checks.contains(.verifiableCredentials) {
      try assertVerifiableCredentials(realm, hasValidUntil: migrationCase.hasValidUntil)
    }
    if checks.contains(.progressionState) {
      assertProgressionState(realm)
    }
    if checks.contains(.orphanCleanup) {
      assertDeletionOfOrphanedObjects(realm, firstMissingDatabaseFeature: migrationCase.orphanCleanupBaseline)
    }
  }

  @Test
  func migrate_fromSchema35_dropsTheActivitiesAndEveryImage() throws {
    let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).realm")
    try autoreleasepool { try writeSchema35Store(at: fileURL) }

    let realm = try migrateRealm(fileURL: fileURL, fromSchemaVersion: 35)

    #expect(realm.objects(CredentialActivityEntity.self).isEmpty)
    #expect(realm.objects(ImageEntity.self).isEmpty)
    #expect(realm.objects(CredentialRenderingEntity.self).isEmpty)
    #expect(realm.objects(CredentialDisplayEntity.self).isEmpty)
  }

  @Test(arguments: [false, true])
  func migrate_fromSchema35_dropsTheActivityMediaNoBatchUses(isCredentialRefreshedSinceTheActivity: Bool) throws {
    let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).realm")
    try autoreleasepool {
      try writeSchema35StoreWithRawData(at: fileURL, isCredentialRefreshedSinceTheActivity: isCredentialRefreshedSinceTheActivity)
    }

    let realm = try migrateRealm(fileURL: fileURL, fromSchemaVersion: 35)

    #expect(realm.objects(CredentialActivityEntity.self).isEmpty)
    #expect(realm.objects(MediaEntity.self).filter { $0.data == Self.rawMetadata }.isEmpty)
    #expect(realm.objects(RawCredentialDataEntity.self).isEmpty)
  }

  @Test(arguments: [UInt64(37), 38])
  func migrate_dropsTheActivityHistoryAndTheMediaOnlyItLinked(fromSchemaVersion: UInt64) throws {
    let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).realm")
    try autoreleasepool { try writeStoreWithActivityMedia(at: fileURL, schemaVersion: fromSchemaVersion) }

    let realm = try migrateRealm(fileURL: fileURL, fromSchemaVersion: fromSchemaVersion)

    #expect(realm.objects(CredentialActivityEntity.self).isEmpty)
    #expect(realm.objects(IssuanceEntity.self).isEmpty)
    #expect(realm.objects(PresentationEntity.self).isEmpty)
    #expect(realm.objects(ImageEntity.self).isEmpty)
    #expect(Set(realm.objects(MediaEntity.self).map(\.data)) == [Data("batch".utf8)])
    let batch = try #require(realm.objects(BatchEntity.self).first)
    #expect(realm.objects(BatchEntity.self).count == 1)
    #expect(Array(batch.media.map(\.data)) == [Data("batch".utf8)])
    #expect(batch.items.count == 1)
    #expect(batch.items.first?.presentationCount == 1)
  }

  @Test
  func migrate_fromDevelopSchema36_convertsTheVcSchemaIntoSharedJsonSchemaMedia() throws {
    Container.shared.trustEnvironmentDidRegex.register { #/.*/# }
    let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).realm")
    try autoreleasepool { try writeDevelopSchema36Store(at: fileURL) }

    let realm = try migrateRealm(fileURL: fileURL, fromSchemaVersion: 36)

    assertSchema38Invariants(realm)
    let credential = try #require(realm.object(ofType: CredentialEntity.self, forPrimaryKey: Self.developCredentialId))
    let batch = try #require(credential.batches.first)
    #expect(batch.items.count == 1)
    #expect(Array(batch.media.map(\.type)) == [.issuerMetadata, .ocaBundle, .jsonSchema])

    let jsonSchema = try #require(batch.media.first { $0.type == .jsonSchema })
    #expect(jsonSchema.data == Self.rawVcSchema)
    #expect(jsonSchema.mimeType == MimeType.json.rawValue)
    #expect(jsonSchema.contentHash == SHA256Hasher().hash(Self.rawVcSchema).hexString)

    #expect(credential.activities.isEmpty)
    #expect(realm.objects(MediaEntity.self).count == 3)
  }

  @Test
  func migrate_fromSchema35_compressedJsonMetadata_isLabeledJson() throws {
    let metadata = try migratedIssuerMetadata(storing: Self.rawMetadata.compressed())

    #expect(metadata.data == Self.rawMetadata)
    #expect(metadata.mimeType == MimeType.json.rawValue)
  }

  @Test
  func migrate_fromSchema35_compressedSignedMetadata_isLabeledJwt() throws {
    let metadata = try migratedIssuerMetadata(storing: Self.rawMetadataJws.compressed())

    #expect(metadata.data == Self.rawMetadataJws)
    #expect(metadata.mimeType == MimeType.jwt.rawValue)
  }

  @Test(arguments: [false, true])
  func migrate_fromSchema35_uncompressedMetadata_isKeptAndLabeledByItsContent(isSigned: Bool) throws {
    let raw = isSigned ? Self.rawMetadataJws : Self.rawMetadata

    let metadata = try migratedIssuerMetadata(storing: raw)

    #expect(metadata.data == raw)
    #expect(metadata.mimeType == (isSigned ? MimeType.jwt.rawValue : MimeType.json.rawValue))
  }

  @Test
  func migrate_fromSchema35_signedMetadata_isTheRowAnIssuanceWriteUpdates() throws {
    let realm = try migratedRealm(storing: Self.rawMetadataJws.compressed())
    let migrated = try #require(realm.objects(MediaEntity.self).first { $0.type == .issuerMetadata })

    let written = MediaEntity(data: Self.rawMetadataJws, type: .issuerMetadata, mimeType: MimeType.jwt.rawValue)

    #expect(written.contentHash == migrated.contentHash)
    #expect(written.mimeType == migrated.mimeType)
  }

  @Test
  func migrateTo37_hasNonTrustedDids_removesNonTrustedCredentialsAndAddsAnnouncement() throws {
    Container.shared.trustEnvironmentDidRegex.register { #/did:example:b/# }

    let realm = try createRealm(from: Realm.Mock.version36Snapshot, schemaVersion: 36)

    let credentials: [CredentialEntity] = realm.objects(CredentialEntity.self).compactMap({ $0 })
    #expect(credentials.count == 1)
    #expect(credentials.first?.issuerDid == "did:example:b")

    let announcements: [NoticeStateEntity] = realm.objects(NoticeStateEntity.self).compactMap({ $0 })
    #expect(announcements.count == 1)
    #expect(try #require(announcements.first?.show))
  }

  @Test
  func migrateTo37_hasTrustedDidsOnly_doesNothing() throws {
    Container.shared.trustEnvironmentDidRegex.register { #/did:example:(?:a|b)/# }

    let realm = try createRealm(from: Realm.Mock.version36Snapshot, schemaVersion: 36)

    #expect(realm.objects(CredentialEntity.self).count == 3)

    let announcements: [NoticeStateEntity] = realm.objects(NoticeStateEntity.self).compactMap({ $0 })
    #expect(announcements.isEmpty)
  }

  // MARK: Private

  private static let currentSchemaVersion: UInt64 = 39
  private static let actorImageHash = "actor-image"
  private static let credentialImageHash = "credential-image"
  private static let rawMetadata = Data(#"{"credential_issuer":"https://issuer"}"#.utf8)
  private static let rawMetadataJws = Data("eyJhbGciOiJFUzI1NiJ9.eyJjcmVkZW50aWFsX2lzc3VlciI6Imh0dHBzOi8vaXNzdWVyIn0.c2lnbmF0dXJl".utf8)
  private static let rawOcaBundle = Data(#"{"capture_bases":[]}"#.utf8)
  private static let rawVcSchema = Data(#"{"type":"object"}"#.utf8)
  private static let developCredentialId = UUID()

  private func writeSchema35Store(at fileURL: URL) throws {
    var configuration = Realm.Configuration(schemaVersion: 35)
    configuration.fileURL = fileURL
    let realm = try Realm(configuration: configuration)

    let rendering = CredentialRenderingEntity()
    rendering.contentHash = "rendering"
    let display = CredentialDisplayEntity()
    display.id = UUID()
    display.logoDataHash = Self.credentialImageHash
    rendering.displays.append(display)

    let actorDisplay = ActivityActorDisplayEntity()
    actorDisplay.imageHash = Self.actorImageHash
    let activity = CredentialActivityEntity()
    activity.id = UUID()
    activity.credentialRendering = rendering
    activity.actorDisplays.append(actorDisplay)

    let credential = CredentialEntity()
    credential.id = UUID()
    credential.credentialRendering = rendering
    credential.activities.append(activity)

    try realm.write {
      realm.add(credential)
      realm.add([image(Self.credentialImageHash), image(Self.actorImageHash)])
    }
  }

  private func writeSchema35StoreWithRawData(at fileURL: URL, isCredentialRefreshedSinceTheActivity: Bool) throws {
    var configuration = Realm.Configuration(schemaVersion: 35)
    configuration.fileURL = fileURL
    let realm = try Realm(configuration: configuration)

    let activityRawData = try rawCredentialData(contentHash: "activity", metadata: Self.rawMetadata)
    let credentialRawData = isCredentialRefreshedSinceTheActivity
      ? try rawCredentialData(contentHash: "refreshed", metadata: Data(#"{"credential_issuer":"https://refreshed"}"#.utf8))
      : activityRawData

    let activity = CredentialActivityEntity()
    activity.id = UUID()
    activity.rawCredentialData = activityRawData

    let credential = CredentialEntity()
    credential.id = UUID()
    credential.rawCredentialData = credentialRawData
    credential.activities.append(activity)

    try realm.write { realm.add(credential) }
  }

  private func migratedIssuerMetadata(storing rawOIDMetadata: Data) throws -> MediaEntity {
    let realm = try migratedRealm(storing: rawOIDMetadata)
    return try #require(realm.objects(MediaEntity.self).first { $0.type == .issuerMetadata })
  }

  private func writeStoreWithActivityMedia(at fileURL: URL, schemaVersion: UInt64) throws {
    var configuration = Realm.Configuration(schemaVersion: schemaVersion)
    configuration.fileURL = fileURL
    let realm = try Realm(configuration: configuration)

    let batchMedia = MediaEntity(data: Data("batch".utf8), type: .ocaBundle, mimeType: nil)
    let presentationMedia = MediaEntity(data: Data("presentation".utf8), type: .authorizationRequest, mimeType: nil)
    let activityOnlyMedia = MediaEntity(data: Data("activity".utf8), type: .issuerMetadata, mimeType: nil)

    let item = BatchItemEntity()
    item.id = UUID()
    item.presentationCount = 1
    let batch = BatchEntity()
    batch.id = UUID()
    batch.state = .accepted
    batch.media.append(batchMedia)
    batch.items.append(item)

    let actorDisplay = ActivityActorDisplayEntity()
    actorDisplay.imageHash = Self.actorImageHash
    let activity = CredentialActivityEntity()
    activity.id = UUID()
    activity.actorDisplays.append(actorDisplay)
    activity.media.append(objectsIn: [batchMedia, presentationMedia, activityOnlyMedia])

    let credential = CredentialEntity()
    credential.id = UUID()
    credential.batches.append(batch)
    credential.activities.append(activity)

    let presentation = PresentationEntity()
    presentation.id = UUID()
    presentation.media.append(objectsIn: [batchMedia, presentationMedia])
    let presentedItem = BatchItemPresentationEntity()
    presentedItem.batchItem = item
    presentation.batchItems.append(presentedItem)

    let issuance = IssuanceEntity()
    issuance.id = UUID()
    issuance.batch = batch

    try realm.write {
      realm.add(credential)
      realm.add(presentation)
      realm.add(issuance)
      realm.add(image(Self.actorImageHash))
    }
  }

  private func migratedRealm(storing rawOIDMetadata: Data) throws -> Realm {
    let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).realm")
    try autoreleasepool { try writeSchema35Store(at: fileURL, rawOIDMetadata: rawOIDMetadata) }
    return try migrateRealm(fileURL: fileURL, fromSchemaVersion: 35, toSchemaVersion: 38)
  }

  private func writeSchema35Store(at fileURL: URL, rawOIDMetadata: Data) throws {
    var configuration = Realm.Configuration(schemaVersion: 35)
    configuration.fileURL = fileURL
    let realm = try Realm(configuration: configuration)

    let rawData = RawCredentialDataEntity()
    rawData.contentHash = "metadata"
    rawData.rawOIDMetadata = rawOIDMetadata

    let activity = CredentialActivityEntity()
    activity.id = UUID()
    activity.rawCredentialData = rawData

    let credential = CredentialEntity()
    credential.id = UUID()
    credential.rawCredentialData = rawData
    credential.activities.append(activity)

    try realm.write { realm.add(credential) }
  }

  private func writeDevelopSchema36Store(at fileURL: URL) throws {
    var configuration = Realm.Configuration(schemaVersion: 36)
    configuration.fileURL = fileURL
    let realm = try Realm(configuration: configuration)

    let rawData = try rawCredentialData(contentHash: "develop", metadata: Self.rawMetadata)
    rawData.rawVcSchema = try Self.rawVcSchema.compressed()

    let bundleItem = BundleItemEntity()
    bundleItem.id = UUID()
    bundleItem.payload = Data("payload".utf8)

    let verifiableCredential = VerifiableCredentialEntity()
    verifiableCredential.id = UUID()
    verifiableCredential.issuer = "did:example:issuer"
    verifiableCredential.bundleItems.append(bundleItem)
    verifiableCredential.nextPresentableBundleItemId = bundleItem.id

    let activity = CredentialActivityEntity()
    activity.id = UUID()
    activity.rawCredentialData = rawData

    let credential = CredentialEntity()
    credential.id = Self.developCredentialId
    credential.format = "vc+sd-jwt"
    credential.rawCredentialData = rawData
    credential.verifiableCredential = verifiableCredential
    credential.activities.append(activity)

    try realm.write { realm.add(credential) }
  }

  private func rawCredentialData(contentHash: String, metadata: Data) throws -> RawCredentialDataEntity {
    let rawCredentialData = RawCredentialDataEntity()
    rawCredentialData.contentHash = contentHash
    rawCredentialData.rawOIDMetadata = try metadata.compressed()
    rawCredentialData.rawOcaBundle = try Self.rawOcaBundle.compressed()
    return rawCredentialData
  }

  private func image(_ contentHash: String) -> ImageEntity {
    let image = ImageEntity()
    image.contentHash = contentHash
    image.image = Data(contentHash.utf8)
    return image
  }

  private func createRealm(from fileURL: URL, schemaVersion: UInt64) throws -> Realm {
    let copiedFile = try copyToSimulator(fileURL)
    return try migrateRealm(fileURL: copiedFile, fromSchemaVersion: schemaVersion)
  }

  private func copyToSimulator(_ fileURL: URL) throws -> URL {
    let manager = FileManager.default
    let documents = try #require(manager.urls(for: .documentDirectory, in: .userDomainMask).first)
    let destination = documents.appendingPathComponent(fileURL.lastPathComponent)
    if manager.fileExists(atPath: destination.path) {
      try manager.removeItem(at: destination)
    }
    try manager.copyItem(at: fileURL, to: destination)
    return destination
  }

  private func migrateRealm(fileURL: URL, fromSchemaVersion: UInt64, toSchemaVersion: UInt64 = currentSchemaVersion) throws -> Realm {
    let versionBeforeMigration = try schemaVersionAtURL(fileURL)
    #expect(versionBeforeMigration == fromSchemaVersion)

    var configuration = Realm.Configuration(
      schemaVersion: toSchemaVersion,
      migrationBlock: { migration, oldVersion in
        Container.shared.migrationService.resolve().migrate(from: oldVersion, to: toSchemaVersion, migration: migration)
      })

    configuration.fileURL = fileURL
    let realm = try Realm(configuration: configuration)

    let versionAfterMigration = try schemaVersionAtURL(fileURL)
    #expect(versionAfterMigration == toSchemaVersion)

    return realm
  }

  private func assertCredentials(_ realm: Realm, hasDeferredCredential: Bool) throws {
    let credentials: [CredentialEntity] = realm.objects(CredentialEntity.self).compactMap({ $0 })
    #expect(credentials.count == (hasDeferredCredential ? 4 : 3))

    #expect(credentials["82407f9a-5f47-40d7-a67b-2e59e311cada"] != nil)
    #expect(credentials["e5d7121f-683c-4775-8cf7-d415de4e339c"] != nil)
    #expect(credentials["84912164-8775-4d14-bf7e-ff08a21b979f"] != nil)
    if hasDeferredCredential {
      #expect(credentials["630c76ed-e712-4f1a-ae7e-6842ee5fa60a"]?.batches.first?.transactionId != nil)
    }
  }

  private func assertRawCredentialDataConvertedToMedia(_ realm: Realm) {
    #expect(realm.objects(RawCredentialDataEntity.self).isEmpty)

    for credential in realm.objects(CredentialEntity.self) {
      #expect(credential.batches.allSatisfy { !$0.media.isEmpty })
    }
  }

  private func issuedBatch(of credential: CredentialEntity) -> BatchEntity? {
    credential.batches.first { $0.transactionId == nil }
  }

  private func assertKeyBindings(_ realm: Realm) {
    let bindings: [KeyBindingEntity] = realm.objects(KeyBindingEntity.self).compactMap({ $0 })
    #expect(bindings.count == 3)
    for binding in bindings {
      assertKeyBinding(binding, bindingType: .hardware)
    }
  }

  private func assertVerifiableCredentials(_ realm: Realm, hasValidUntil: Bool) throws {
    let credentials: [CredentialEntity] = realm.objects(CredentialEntity.self).compactMap({ $0 })
    #expect(credentials.count == 3)

    for credential in credentials {
      #expect(issuedBatch(of: credential)?.items.isEmpty == false, "Missing issued batch item on \(credential.id)")
    }

    try assertVerifiableCredential(
      #require(credentials["84912164-8775-4d14-bf7e-ff08a21b979f"]),
      issuer: "did:tdw:QmXteH1UtiERDjYSYd4xqG8QEBnwkqw7P9GHv6JQ9xqfNK:identifier-reg-r.trust-infra.swiyu.admin.ch:api:v1:did:b6aca1a5-8d71-4cfc-ad50-7f73314399b7",
      payloadCount: 584950,
      keyBindingId: "AFEED6F6-B3EC-41F6-B4EB-440BEB7BAD97",
      validFrom: Date(timeIntervalSinceReferenceDate: 732960000),
      validUntil: hasValidUntil ? Date(timeIntervalSinceReferenceDate: 851990400) : nil) // chasseral

    try assertVerifiableCredential(
      #require(credentials["82407f9a-5f47-40d7-a67b-2e59e311cada"]),
      issuer: "did:tdw:QmRhsT9rVEQWc2xqk19Lvgqo5qE5ufPqsujkbPSvZDNPUg:identifier-reg-a.trust-infra.swiyu-int.admin.ch:api:v1:did:3761f0a3-f7c1-44a0-bab9-aa7a4a4bc596",
      payloadCount: 170047,
      keyBindingId: "1C870514-85D5-4EF6-83CE-B2D4D2580833",
      validFrom: nil,
      validUntil: nil) // BCS

    try assertVerifiableCredential(
      #require(credentials["e5d7121f-683c-4775-8cf7-d415de4e339c"]),
      issuer: "did:tdw:QmXuXpFHTpTVc8JkSpAvo5gKrxXmiw5sBPgVBPPko9kFNd:identifier-reg-r.trust-infra.swiyu.admin.ch:api:v1:did:170f8027-bc5b-4a38-96a3-5037257d3701",
      payloadCount: 67045,
      keyBindingId: "A0822BB1-B99F-45DF-BB56-DE1C8A96C00A",
      validFrom: Date(timeIntervalSinceReferenceDate: 746575200),
      validUntil: hasValidUntil ? Date(timeIntervalSinceReferenceDate: 851990400) : nil) // eLFA
  }

  private func assertVerifiableCredential(
    _ credential: CredentialEntity,
    statusListState: BatchItemEntity.StatusListState = .valid,
    state: BatchEntity.State = .accepted,
    issuer: String,
    payloadCount: Int,
    keyBindingId: String,
    validFrom: Date? = nil,
    validUntil: Date? = nil) throws
  {
    #expect(credential.batches.count == 1)
    let authentication = try #require(credential.authentication)
    guard let batch = issuedBatch(of: credential) else {
      Issue.record("No issued batch found for \(credential.id)")
      return
    }

    #expect(authentication.tokenType == "bearer")
    #expect(credential.issuerDid == issuer)
    #expect(batch.state == state)
    #expect(batch.items.count == 1)
    #expect(batch.items.first?.payload?.count == payloadCount)
    #expect(batch.items.first?.statusListState == statusListState)
    #expect(batch.items.first?.presentationCount == 0)
    #expect(batch.items.first?.keyBinding?.id.uuidString == keyBindingId)
    #expect(batch.validFrom == validFrom)
    #expect(batch.validUntil == validUntil)
  }

  private func assertProgressionState(_ realm: Realm) {
    for credential in realm.objects(CredentialEntity.self) {
      if let batch = issuedBatch(of: credential) {
        #expect(batch.state == .accepted)
      }
    }
  }

  private func assertBundleItemsAndDeferredKeyBindingsMigration(_ realm: Realm, hasDeferredCredential: Bool) throws {
    let credentials: [CredentialEntity] = realm.objects(CredentialEntity.self).compactMap({ $0 })

    let keyBindingIdsByCredentialId = [
      "82407f9a-5f47-40d7-a67b-2e59e311cada": "1C870514-85D5-4EF6-83CE-B2D4D2580833",
      "84912164-8775-4d14-bf7e-ff08a21b979f": "AFEED6F6-B3EC-41F6-B4EB-440BEB7BAD97",
      "e5d7121f-683c-4775-8cf7-d415de4e339c": "A0822BB1-B99F-45DF-BB56-DE1C8A96C00A",
    ]

    for (credentialId, keyBindingId) in keyBindingIdsByCredentialId {
      guard let credential = credentials[credentialId], let batch = issuedBatch(of: credential) else {
        Issue.record("Missing issued batch for credential with id \(credentialId)")
        continue
      }
      #expect(batch.items.count == 1)
      #expect(batch.items.first?.presentationCount == 0)
      assertKeyBinding(batch.items.first?.keyBinding, id: keyBindingId, bindingType: .hardware)
    }

    guard hasDeferredCredential else {
      return
    }

    let deferredCredentialOwnerId = try #require(UUID(uuidString: "630c76ed-e712-4f1a-ae7e-6842ee5fa60a"), "Invalid deferred credential id")

    let credential = realm.object(ofType: CredentialEntity.self, forPrimaryKey: deferredCredentialOwnerId)
    guard let credential, let batch = credential.batches.first(where: { $0.transactionId != nil }) else {
      Issue.record("Missing deferred batch")
      return
    }

    #expect(credential.issuerDid == nil)
    #expect(batch.state == .notYetAccepted)
    #expect(batch.items.count == 1)
    #expect(batch.items.first?.payload == nil)
    assertKeyBinding(batch.items.first?.keyBinding, bindingType: .software)

    let authentication = try #require(credential.authentication)
    #expect(authentication.accessToken == "dc7c4681-2fc4-454a-9d3f-0997926cf8d5")
    #expect(authentication.tokenType == "bearer")
    #expect(authentication.refreshToken == nil)
    #expect(authentication.dpopKeyBinding == nil)
  }

  private func assertKeyBinding(_ keyBinding: KeyBindingEntity?, id: String? = nil, bindingType: KeyBindingEntity.BindingType) {
    guard let keyBinding else {
      Issue.record("Missing key binding")
      return
    }

    if let id {
      #expect(keyBinding.id.uuidString == id)
    }
    #expect(keyBinding.algorithm == .es256)
    #expect(keyBinding.bindingType == bindingType)
    #expect(keyBinding.keychainAlias == keyBinding.id.uuidString)
  }

  private func assertSchema38Invariants(_ realm: Realm) {
    #expect(realm.objects(VerifiableCredentialEntity.self).isEmpty)
    #expect(realm.objects(DeferredCredentialEntity.self).isEmpty)
    #expect(realm.objects(BundleItemEntity.self).isEmpty)
    #expect(realm.objects(BatchDataEntity.self).isEmpty)
    #expect(realm.objects(CredentialKeyBindingEntity.self).isEmpty)
    #expect(realm.objects(DPoPBindingEntity.self).isEmpty)

    let credentials = realm.objects(CredentialEntity.self)
    #expect(credentials.allSatisfy { !$0.batches.isEmpty && $0.rawCredentialData == nil && $0.verifiableCredential == nil && $0.deferredCredential == nil })
    #expect(credentials.allSatisfy { $0.authentication?.dpopBinding == nil })

    let batches = credentials.flatMap { Array($0.batches) }
    let items = batches.flatMap { Array($0.items) }
    let keyBindingIds = Set(items.compactMap(\.keyBinding?.id))
      .union(credentials.compactMap { $0.authentication?.dpopKeyBinding?.id })
    #expect(realm.objects(BatchEntity.self).count == batches.count)
    #expect(realm.objects(BatchItemEntity.self).count == items.count)
    #expect(realm.objects(KeyBindingEntity.self).count == keyBindingIds.count)

    #expect(realm.objects(CredentialActivityEntity.self).isEmpty)
    #expect(realm.objects(ImageEntity.self).isEmpty)

    let linkedMediaHashes = Set(batches.flatMap { $0.media.map(\.contentHash) })
    #expect(realm.objects(MediaEntity.self).allSatisfy { linkedMediaHashes.contains($0.contentHash) })
    #expect(realm.objects(MediaEntity.self).allSatisfy { $0.contentHash == SHA256Hasher().hash($0.data).hexString })

    #expect(realm.objects(RawCredentialDataEntity.self).isEmpty)

    #expect(realm.objects(CredentialRenderingEntity.self).isEmpty)
    #expect(realm.objects(CredentialDisplayEntity.self).isEmpty)
    #expect(realm.objects(CredentialIssuerDisplayEntity.self).isEmpty)
    #expect(realm.objects(CredentialClaimClusterEntity.self).isEmpty)
    #expect(realm.objects(CredentialClaimClusterDisplayEntity.self).isEmpty)
    #expect(realm.objects(CredentialClaimEntity.self).isEmpty)
    #expect(realm.objects(CredentialClaimDisplayEntity.self).isEmpty)

    #expect(credentials.allSatisfy { $0.credentialRendering == nil })
  }

  private func assertDeletionOfOrphanedObjects(_ realm: Realm, firstMissingDatabaseFeature: DatabaseFeature) {
    let deferredCredentialCount = firstMissingDatabaseFeature.getDeferredCredentialCount()
    #expect(realm.objects(KeyBindingEntity.self).count == firstMissingDatabaseFeature.getKeyBindingCount())
    #expect(realm.objects(BatchEntity.self).count == 3 + deferredCredentialCount)
    #expect(realm.objects(BatchItemEntity.self).count == 3 + deferredCredentialCount)
    #expect(realm.objects(BatchEntity.self).filter("transactionId != nil").count == deferredCredentialCount)
    #expect(realm.objects(EIDRequestStateEntity.self).isEmpty)
  }
}

extension [CredentialEntity] {
  fileprivate subscript (id: String) -> Element? {
    first(where: { $0.id.uuidString.lowercased() == id })
  }
}
