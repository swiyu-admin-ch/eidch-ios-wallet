import BITCore
import BITCredentialShared
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITActivity
@testable import BITEntities

// MARK: - ActivityRepositoryTests

@MainActor
@Suite(.container, .serialized)
struct ActivityRepositoryTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())
    repository = ActivityRepository()
  }

  // MARK: Internal

  @Test(arguments: [true, false])
  func activityHistoryEnabledSubject_reflectsTheStoredPreference(isEnabled: Bool) {
    UserDefaults.standard.set(isEnabled, forKey: Self.activityHistoryEnabledKey)

    let repository = ActivityRepository()

    #expect(repository.activityHistoryEnabledSubject.value == isEnabled)
  }

  @Test(arguments: [true, false])
  func isActivityHistoryEnabled_returnsTheStoredPreference(isEnabled: Bool) throws {
    UserDefaults.standard.set(isEnabled, forKey: Self.activityHistoryEnabledKey)

    #expect(try repository.isActivityHistoryEnabled() == isEnabled)
  }

  @Test
  func setActivityHistoryEnabled_storesAndPublishesTheValue() throws {
    UserDefaults.standard.set(false, forKey: Self.activityHistoryEnabledKey)
    let repository = ActivityRepository()

    try repository.setActivityHistoryEnabled(true)

    #expect(UserDefaults.standard.bool(forKey: Self.activityHistoryEnabledKey))
    #expect(repository.activityHistoryEnabledSubject.value)
  }

  @Test
  func getAll_mergesIssuancesAndPresentationsOfTheCredentialNewestFirst() async throws {
    let fixture = try makeCredential()
    let issuance = try addIssuance(of: fixture.batch, createdAt: Self.date(1))
    let accepted = try addPresentation(of: fixture.item, state: .accepted, createdAt: Self.date(3))
    let declined = try addPresentation(of: fixture.item, state: .declined, createdAt: Self.date(2))
    let otherCredential = try makeCredential()
    _ = try addIssuance(of: otherCredential.batch, createdAt: Self.date(4))
    _ = try addPresentation(of: otherCredential.item, state: .accepted, createdAt: Self.date(5))

    let records = try await repository.getAll(for: fixture.credentialId, limit: Int.max)

    #expect(records == [
      ActivityRecord(id: accepted.id, type: .presentationAccepted, createdAt: Self.date(3), actor: .verifier(requestObject: Self.requestObject)),
      ActivityRecord(id: declined.id, type: .presentationDeclined, createdAt: Self.date(2), actor: .verifier(requestObject: Self.requestObject)),
      ActivityRecord(id: issuance.id, type: .issuance, createdAt: Self.date(1), actor: .issuer(batchId: fixture.batch.id)),
    ])
  }

  @Test
  func getAll_limit_keepsTheNewestRecords() async throws {
    let fixture = try makeCredential()
    _ = try addIssuance(of: fixture.batch, createdAt: Self.date(1))
    let newest = try addPresentation(of: fixture.item, state: .accepted, createdAt: Self.date(3))
    let second = try addPresentation(of: fixture.item, state: .declined, createdAt: Self.date(2))

    let records = try await repository.getAll(for: fixture.credentialId, limit: 2)

    #expect(records.map(\.id) == [newest.id, second.id])
  }

  @Test
  func getAll_noActivity_returnsNothing() async throws {
    let fixture = try makeCredential()

    let records = try await repository.getAll(for: fixture.credentialId, limit: Int.max)

    #expect(records.isEmpty)
  }

  @Test
  func getAll_unknownCredential_throwsCredentialNotFound() async {
    await #expect(throws: ActivityRepositoryError.credentialNotFound) {
      try await repository.getAll(for: UUID(), limit: Int.max)
    }
  }

  @Test
  func getDetail_issuance_readsTheAcceptedBatchAndItsCredential() async throws {
    let fixture = try makeCredential(batchMedia: [
      MediaEntity(data: Data("signed metadata".utf8), type: .issuerMetadata, mimeType: MimeType.jwt.rawValue),
      MediaEntity(data: Data("oca bundle".utf8), type: .ocaBundle, mimeType: nil),
      MediaEntity(data: Self.statement, type: .nonComplianceTrustListStatement, mimeType: MimeType.jwt.rawValue),
    ])
    let issuance = try addIssuance(of: fixture.batch, createdAt: Self.date(1))

    let record = try await repository.getDetail(issuance.id)

    #expect(record == .issuance(IssuanceActivityRecord(
      id: issuance.id,
      createdAt: Self.date(1),
      batchId: fixture.batch.id,
      displayedItemId: fixture.item.id,
      displayedItemPayload: Self.payload,
      status: .valid,
      issuerDid: Self.issuerDid,
      issuerUrl: Self.issuerUrl,
      signedMetadataJwt: "signed metadata",
      ocaBundle: "oca bundle",
      complianceStatement: Self.statement)))
  }

  @Test
  func getDetail_issuance_unsignedMetadata_hasNoSignedMetadataJwt() async throws {
    let fixture = try makeCredential(batchMedia: [
      MediaEntity(data: Data("metadata".utf8), type: .issuerMetadata, mimeType: "application/json"),
    ])
    let issuance = try addIssuance(of: fixture.batch, createdAt: Self.date(1))

    guard case .issuance(let record) = try await repository.getDetail(issuance.id) else {
      Issue.record("Expected an issuance record")
      return
    }
    #expect(record.signedMetadataJwt == nil)
    #expect(record.complianceStatement == nil)
  }

  @Test
  func getDetail_issuance_showsTheStatusSavedAtAcceptance() async throws {
    let fixture = try makeCredential()
    let issuance = try addIssuance(of: fixture.batch, createdAt: Self.date(1), statusListState: .valid)
    try realm.write { fixture.item.statusListState = .revoked }

    guard case .issuance(let record) = try await repository.getDetail(issuance.id) else {
      Issue.record("Expected an issuance record")
      return
    }
    #expect(record.status == .valid)
  }

  @Test(arguments: [(validUntil: 5.0, expected: CredentialStatus.valid), (validUntil: 0.5, expected: .expired)])
  func getDetail_issuance_evaluatesTheValidityAtTheIssuanceDate(validUntil: TimeInterval, expected: CredentialStatus) async throws {
    let fixture = try makeCredential(validUntil: Self.date(validUntil))
    let issuance = try addIssuance(of: fixture.batch, createdAt: Self.date(1))

    guard case .issuance(let record) = try await repository.getDetail(issuance.id) else {
      Issue.record("Expected an issuance record")
      return
    }
    #expect(record.status == expected)
  }

  @Test(arguments: [(validUntil: 5.0, expected: CredentialStatus.valid), (validUntil: 1.0, expected: .expired)])
  func getDetail_presentation_evaluatesTheValidityAtThePresentationDate(validUntil: TimeInterval, expected: CredentialStatus) async throws {
    let fixture = try makeCredential(validUntil: Self.date(validUntil))
    let presentation = try addPresentation(of: fixture.item, state: .accepted, createdAt: Self.date(2))

    guard case .presentation(let record) = try await repository.getDetail(presentation.id) else {
      Issue.record("Expected a presentation record")
      return
    }
    #expect(record.status == expected)
  }

  @Test
  func getDetail_presentation_readsThePresentedItemWithItsFrozenStatus() async throws {
    let fixture = try makeCredential()
    let presentation = try addPresentation(
      of: fixture.item,
      state: .declined,
      createdAt: Self.date(2),
      statusListState: .suspended,
      media: [MediaEntity(data: Self.statement, type: .nonComplianceTrustListStatement, mimeType: MimeType.jwt.rawValue)])
    try realm.write { fixture.item.statusListState = .revoked }

    let record = try await repository.getDetail(presentation.id)

    #expect(record == .presentation(PresentationActivityRecord(
      id: presentation.id,
      type: .presentationDeclined,
      createdAt: Self.date(2),
      verifierDid: Self.verifierDid,
      requestObject: Self.requestObject,
      presentedItemId: fixture.item.id,
      status: .suspended,
      issuerDid: Self.issuerDid,
      complianceStatement: Self.statement)))
  }

  @Test
  func getDetail_unknownId_throwsActivityNotFound() async {
    await #expect(throws: ActivityRepositoryError.activityNotFound) {
      try await repository.getDetail(UUID())
    }
  }

  @Test
  func delete_issuance_deletesTheRowAndItsStatementAndKeepsTheBatch() async throws {
    let fixture = try makeCredential(batchMedia: [MediaEntity(data: Self.statement, type: .nonComplianceTrustListStatement, mimeType: nil)])
    let issuance = try addIssuance(of: fixture.batch, createdAt: Self.date(1))

    try await repository.delete(issuance.id)

    realm.refresh()
    #expect(realm.objects(IssuanceEntity.self).isEmpty)
    #expect(realm.object(ofType: BatchEntity.self, forPrimaryKey: fixture.batch.id) != nil)
    #expect(realm.object(ofType: BatchItemEntity.self, forPrimaryKey: fixture.item.id) != nil)
    #expect(realm.objects(KeyBindingEntity.self).count == 1)
    #expect(realm.objects(MediaEntity.self).isEmpty)
  }

  @Test
  func delete_presentation_deletesTheRowAndItsOrphanedMedia() async throws {
    let fixture = try makeCredential()
    let presentation = try addPresentation(
      of: fixture.item,
      state: .accepted,
      createdAt: Self.date(1),
      media: [MediaEntity(data: Self.statement, type: .nonComplianceTrustListStatement, mimeType: nil)])

    try await repository.delete(presentation.id)

    realm.refresh()
    #expect(realm.objects(PresentationEntity.self).isEmpty)
    #expect(realm.objects(MediaEntity.self).isEmpty)
    #expect(realm.object(ofType: BatchItemEntity.self, forPrimaryKey: fixture.item.id) != nil)
    #expect(realm.objects(KeyBindingEntity.self).count == 1)
  }

  @Test
  func delete_presentation_keepsTheRequestObjectAnotherPresentationStillUses() async throws {
    let fixture = try makeCredential()
    let presentation = try addPresentation(of: fixture.item, state: .accepted, createdAt: Self.date(1))
    let other = try addPresentation(of: fixture.item, state: .accepted, createdAt: Self.date(2))

    try await repository.delete(presentation.id)

    realm.refresh()
    #expect(Array(realm.objects(PresentationEntity.self).map(\.id)) == [other.id])
    #expect(Array(realm.objects(MediaEntity.self).map(\.data)) == [Self.requestObject])
  }

  @Test
  func delete_unknownId_throwsActivityNotFound() async {
    await #expect(throws: ActivityRepositoryError.activityNotFound) {
      try await repository.delete(UUID())
    }
  }

  @Test
  func deleteAll_deletesEveryActivityAndItsMediaButKeepsTheCredentials() async throws {
    let fixture = try makeCredential(batchMedia: [MediaEntity(data: Data("oca bundle".utf8), type: .ocaBundle, mimeType: nil)])
    let otherCredential = try makeCredential()
    _ = try addIssuance(of: fixture.batch, createdAt: Self.date(1))
    _ = try addIssuance(of: otherCredential.batch, createdAt: Self.date(2))
    _ = try addPresentation(
      of: fixture.item,
      state: .accepted,
      createdAt: Self.date(3),
      media: [MediaEntity(data: Self.statement, type: .nonComplianceTrustListStatement, mimeType: nil)])
    _ = try addPresentation(of: otherCredential.item, state: .declined, createdAt: Self.date(4))

    try await repository.deleteAll()

    realm.refresh()
    #expect(realm.objects(IssuanceEntity.self).isEmpty)
    #expect(realm.objects(PresentationEntity.self).isEmpty)
    #expect(Array(realm.objects(MediaEntity.self).map(\.type)) == [.ocaBundle])
    #expect(realm.objects(CredentialEntity.self).count == 2)
    #expect(realm.objects(BatchEntity.self).count == 2)
    #expect(realm.objects(BatchItemEntity.self).count == 2)
    #expect(realm.objects(KeyBindingEntity.self).count == 2)
  }

  @Test
  func deleteAll_alsoDeletesRequestObjectsAndStatementsLeftBehindEarlier() async throws {
    _ = try makeCredential(batchMedia: [MediaEntity(data: Data("oca bundle".utf8), type: .ocaBundle, mimeType: nil)])
    try realm.write {
      realm.add(MediaEntity(data: Data("orphaned request".utf8), type: .authorizationRequest, mimeType: nil))
      realm.add(MediaEntity(data: Data("orphaned statement".utf8), type: .nonComplianceTrustListStatement, mimeType: nil))
      realm.add(MediaEntity(data: Data("standalone image".utf8), type: .image, mimeType: nil))
    }

    try await repository.deleteAll()

    realm.refresh()
    #expect(Set(realm.objects(MediaEntity.self).map(\.type)) == [.ocaBundle, .image])
  }

  // MARK: Private

  private struct CredentialFixture {
    let credentialId: UUID
    let batch: BatchEntity
    let item: BatchItemEntity
  }

  private static let activityHistoryEnabledKey = "isActivityHistoryEnabled"
  private static let issuerDid = "did:example:issuer"
  private static let issuerUrl = "https://issuer.example"
  private static let verifierDid = "did:example:verifier"
  private static let payload = Data("payload".utf8)
  private static let requestObject = Data("header.payload.signature".utf8)
  private static let statement = Data("statement".utf8)

  private let realm: Realm
  private let repository: ActivityRepositoryProtocol

  private static func date(_ seconds: TimeInterval) -> Date {
    Date(timeIntervalSinceReferenceDate: seconds)
  }

  private func makeCredential(batchMedia: [MediaEntity] = [], validUntil: Date? = nil) throws -> CredentialFixture {
    let item = BatchItemEntity.Mock.create(payload: Self.payload, keyBinding: KeyBindingEntity.Mock.create(), statusListState: .valid)
    let batch = BatchEntity.Mock.create(validUntil: validUntil, items: [item], media: batchMedia)
    let credential = try CredentialEntity.Mock.create(issuerUrl: Self.issuerUrl, issuerDid: Self.issuerDid, batches: [batch])
    realm.refresh()
    return try CredentialFixture(
      credentialId: credential.id,
      batch: #require(realm.object(ofType: BatchEntity.self, forPrimaryKey: batch.id)),
      item: #require(realm.object(ofType: BatchItemEntity.self, forPrimaryKey: item.id)))
  }

  private func addIssuance(
    of batch: BatchEntity,
    createdAt: Date,
    statusListState: BatchItemEntity.StatusListState = .valid)
    throws -> IssuanceEntity
  {
    let issuance = IssuanceEntity.Mock.create(batch: batch, statusListState: statusListState, createdAt: createdAt)
    try realm.write { realm.add(issuance) }
    return issuance
  }

  private func addPresentation(
    of item: BatchItemEntity,
    state: PresentationEntity.State,
    createdAt: Date,
    statusListState: BatchItemEntity.StatusListState = .valid,
    media: [MediaEntity] = [])
    throws -> PresentationEntity
  {
    let presentation = PresentationEntity.Mock.create(
      verifierDid: Self.verifierDid,
      state: state,
      createdAt: createdAt,
      batchItems: [BatchItemPresentationEntity.Mock.create(batchItem: item, statusListState: statusListState)],
      media: [MediaEntity(data: Self.requestObject, type: .authorizationRequest, mimeType: MimeType.jwt.rawValue)] + media)
    try realm.write { realm.add(presentation, update: .modified) }
    return presentation
  }
}
