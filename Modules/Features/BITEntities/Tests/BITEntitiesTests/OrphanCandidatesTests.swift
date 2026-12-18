import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITEntities

// MARK: - OrphanCandidatesTests

@MainActor
@Suite(.container)
struct OrphanCandidatesTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())
  }

  // MARK: Internal

  @Test
  func deleteOrphans_rowsStillOwnedAfterAnUnchangedUpdate_areKept() throws {
    let credential = CredentialEntity()
    let media = makeMedia("oca")
    let mediaHash = media.contentHash
    try save(image: Self.logoHash)
    try save(credential: credential)
    try attachActivity(media: [media], actorImageHash: Self.logoHash, to: credential)

    try deleteOrphans(among: OrphanCandidates(credential))

    #expect(realm.object(ofType: MediaEntity.self, forPrimaryKey: mediaHash) != nil)
    #expect(realm.object(ofType: ImageEntity.self, forPrimaryKey: Self.logoHash) != nil)
  }

  @Test
  func deleteOrphans_rowsReleasedByADeletedCredential_areRemoved() throws {
    let credential = CredentialEntity()
    let media = makeMedia("oca")
    let mediaHash = media.contentHash
    try save(image: Self.logoHash)
    try save(credential: credential)
    try attachActivity(media: [media], actorImageHash: Self.logoHash, to: credential)

    let candidates = OrphanCandidates(credential)
    try dataStore.delete(credential)
    try deleteOrphans(among: candidates)

    #expect(realm.object(ofType: MediaEntity.self, forPrimaryKey: mediaHash) == nil)
    #expect(realm.object(ofType: ImageEntity.self, forPrimaryKey: Self.logoHash) == nil)
  }

  @Test
  func deleteOrphans_imageStillUsedByAnotherActivity_isKept() throws {
    let credential = CredentialEntity()
    try save(image: Self.logoHash)
    try save(credential: credential)
    try attachActivity(media: [makeMedia("oca")], actorImageHash: Self.logoHash, to: credential)
    try saveActivity(actorImageHash: Self.logoHash)

    let candidates = OrphanCandidates(credential)
    try dataStore.delete(credential)
    try deleteOrphans(among: candidates)

    #expect(realm.object(ofType: ImageEntity.self, forPrimaryKey: Self.logoHash) != nil)
  }

  @Test
  func deleteOrphans_unrelatedOrphan_isKept() throws {
    let credential = CredentialEntity()
    let released = makeMedia("released")
    let unrelated = makeMedia("unrelated")
    let releasedHash = released.contentHash
    let unrelatedHash = unrelated.contentHash
    try save(credential: credential)
    try attachActivity(media: [released], actorImageHash: nil, to: credential)
    try realm.write { realm.add(unrelated) }

    let candidates = OrphanCandidates(credential)
    try dataStore.delete(credential)
    try deleteOrphans(among: candidates)

    #expect(realm.object(ofType: MediaEntity.self, forPrimaryKey: releasedHash) == nil)
    #expect(realm.object(ofType: MediaEntity.self, forPrimaryKey: unrelatedHash) != nil)
  }

  @Test(arguments: [true, false])
  func deleteOrphans_mediaOfADeletedBatch_isKeptOnlyWhileAnotherBatchLinksIt(isLinkedElsewhere: Bool) throws {
    let media = MediaEntity(data: Data("oca".utf8), type: .ocaBundle, mimeType: nil)
    let mediaHash = media.contentHash
    let credential = CredentialEntity()
    credential.batches.append(BatchEntity.Mock.create(media: [media]))
    try save(credential: credential)
    if isLinkedElsewhere {
      let other = CredentialEntity()
      try realm.write {
        realm.add(other, update: .modified)
        other.batches.append(BatchEntity.Mock.create(media: [media]))
      }
    }

    let candidates = OrphanCandidates(credential)
    try realm.write {
      realm.delete(credential.batches)
      realm.delete(credential)
    }
    try deleteOrphans(among: candidates)

    #expect((realm.object(ofType: MediaEntity.self, forPrimaryKey: mediaHash) != nil) == isLinkedElsewhere)
  }

  @Test(arguments: [true, false])
  func deleteOrphans_mediaOfAReplacedBatch_isKeptOnlyWhileAnActivityLinksIt(isLinkedByAnActivity: Bool) throws {
    let media = makeMedia("previous metadata")
    let mediaHash = media.contentHash
    let credential = CredentialEntity()
    credential.batches.append(BatchEntity.Mock.create(media: [media]))
    try save(credential: credential)
    if isLinkedByAnActivity {
      try attachActivity(media: [media], actorImageHash: nil, to: credential)
    }

    let candidates = OrphanCandidates(credential)
    try realm.write {
      credential.batches.first?.media.removeAll()
      credential.batches.first?.media.append(makeMedia("refreshed metadata"))
    }
    try deleteOrphans(among: candidates)

    #expect((realm.object(ofType: MediaEntity.self, forPrimaryKey: mediaHash) != nil) == isLinkedByAnActivity)
  }

  @Test(arguments: [true, false])
  func deleteOrphans_mediaOfADeletedPresentation_isKeptOnlyWhileAnotherPresentationLinksIt(isLinkedElsewhere: Bool) throws {
    let media = MediaEntity(data: Data("request object".utf8), type: .authorizationRequest, mimeType: nil)
    let mediaHash = media.contentHash
    let presentation = PresentationEntity.Mock.create(media: [media])
    try realm.write { realm.add(presentation) }
    if isLinkedElsewhere {
      try realm.write { realm.add(PresentationEntity.Mock.create(media: [media])) }
    }

    let candidates = OrphanCandidates(presentation)
    try dataStore.delete(presentation)
    try deleteOrphans(among: candidates)

    #expect((realm.object(ofType: MediaEntity.self, forPrimaryKey: mediaHash) != nil) == isLinkedElsewhere)
  }

  @Test
  func deleteOrphans_mediaOfADeletedPresentation_isKeptWhileABatchLinksIt() throws {
    let media = makeMedia("shared content")
    let mediaHash = media.contentHash
    let credential = CredentialEntity()
    credential.batches.append(BatchEntity.Mock.create(media: [media]))
    try save(credential: credential)
    let presentation = PresentationEntity.Mock.create(media: [media])
    try realm.write { realm.add(presentation) }

    let candidates = OrphanCandidates(presentation)
    try dataStore.delete(presentation)
    try deleteOrphans(among: candidates)

    #expect(realm.object(ofType: MediaEntity.self, forPrimaryKey: mediaHash) != nil)
  }

  @Test(arguments: [true, false])
  func deleteOrphans_complianceStatementOfADeletedIssuance_isKeptOnlyWhileAPresentationLinksIt(isLinkedByAPresentation: Bool) throws {
    let statement = makeStatement()
    let statementHash = statement.contentHash
    let batch = BatchEntity.Mock.create(media: [statement, makeMedia("oca")])
    let credential = CredentialEntity()
    credential.batches.append(batch)
    try save(credential: credential)
    let issuance = IssuanceEntity(batch: batch, statusListState: .valid)
    try realm.write { realm.add(issuance) }
    if isLinkedByAPresentation {
      try realm.write { realm.add(PresentationEntity.Mock.create(media: [statement])) }
    }

    let candidates = OrphanCandidates(issuance)
    try realm.write { realm.delete(issuance) }
    try deleteOrphans(among: candidates)

    #expect((realm.object(ofType: MediaEntity.self, forPrimaryKey: statementHash) != nil) == isLinkedByAPresentation)
    #expect(batch.media.map(\.type) == (isLinkedByAPresentation ? [.nonComplianceTrustListStatement, .ocaBundle] : [.ocaBundle]))
  }

  @Test(arguments: [true, false])
  func deleteOrphans_complianceStatementOfADeletedPresentation_isKeptOnlyWhileAnIssuedBatchLinksIt(isLinkedByAnIssuance: Bool) throws {
    let statement = makeStatement()
    let statementHash = statement.contentHash
    let batch = BatchEntity.Mock.create(media: [statement])
    let credential = CredentialEntity()
    credential.batches.append(batch)
    try save(credential: credential)
    if isLinkedByAnIssuance {
      try realm.write { realm.add(IssuanceEntity(batch: batch, statusListState: .valid)) }
    }
    let presentation = PresentationEntity.Mock.create(media: [statement])
    try realm.write { realm.add(presentation) }

    let candidates = OrphanCandidates(presentation)
    try realm.write { realm.delete(presentation) }
    try deleteOrphans(among: candidates)

    #expect((realm.object(ofType: MediaEntity.self, forPrimaryKey: statementHash) != nil) == isLinkedByAnIssuance)
  }

  @Test
  func deleteOrphans_requestObjectOfAPresentationReleasedWithItsCredential_isRemoved() throws {
    let item = BatchItemEntity.Mock.create()
    let credential = CredentialEntity()
    credential.batches.append(BatchEntity.Mock.create(items: [item]))
    try save(credential: credential)
    let requestObject = MediaEntity(data: Data("request object".utf8), type: .authorizationRequest, mimeType: nil)
    let requestObjectHash = requestObject.contentHash
    let presentation = PresentationEntity.Mock.create(batchItems: [BatchItemPresentationEntity(item)], media: [requestObject])
    try realm.write { realm.add(presentation) }

    let candidates = OrphanCandidates(credential)
    try realm.write {
      realm.delete(presentation)
      realm.delete(credential.batches.flatMap(\.items))
      realm.delete(credential.batches)
      realm.delete(credential)
    }
    try deleteOrphans(among: candidates)

    #expect(realm.object(ofType: MediaEntity.self, forPrimaryKey: requestObjectHash) == nil)
  }

  @Test
  func credentialPresentations_areThePresentationsOfItsItems() throws {
    let item = BatchItemEntity.Mock.create()
    let credential = CredentialEntity()
    credential.batches.append(BatchEntity.Mock.create(items: [item]))
    try save(credential: credential)
    let presentation = PresentationEntity.Mock.create(batchItems: [BatchItemPresentationEntity(item)])
    let unrelated = PresentationEntity.Mock.create(batchItems: [BatchItemPresentationEntity(BatchItemEntity.Mock.create())])
    try realm.write { realm.add([presentation, unrelated]) }

    #expect(credential.presentations.map(\.id) == [presentation.id])
  }

  // MARK: Private

  private static let logoHash = "logo-hash"

  private let realm: Realm
  private let dataStore = Container.shared.dataStore()

  private func makeMedia(_ content: String) -> MediaEntity {
    MediaEntity(data: Data(content.utf8), type: .ocaBundle, mimeType: nil)
  }

  private func makeStatement() -> MediaEntity {
    MediaEntity(data: Data("compliance statement".utf8), type: .nonComplianceTrustListStatement, mimeType: nil)
  }

  private func save(image hash: String) throws {
    let image = ImageEntity()
    image.contentHash = hash
    image.image = Data("image".utf8)
    try realm.write { realm.add(image, update: .modified) }
  }

  private func makeActivity(actorImageHash: String?) -> CredentialActivityEntity {
    let activity = CredentialActivityEntity()
    activity.id = UUID()
    if let actorImageHash {
      let actorDisplay = ActivityActorDisplayEntity()
      actorDisplay.imageHash = actorImageHash
      activity.actorDisplays.append(actorDisplay)
    }
    return activity
  }

  private func saveActivity(actorImageHash: String) throws {
    let activity = makeActivity(actorImageHash: actorImageHash)
    try realm.write { realm.add(activity) }
  }

  private func attachActivity(media: [MediaEntity], actorImageHash: String?, to credential: CredentialEntity) throws {
    let activity = makeActivity(actorImageHash: actorImageHash)
    try realm.write {
      activity.media.append(objectsIn: media)
      credential.activities.append(activity)
    }
  }

  private func deleteOrphans(among candidates: OrphanCandidates) throws {
    try dataStore.write { realm in
      candidates.deleteOrphans(in: realm)
    }
  }

  private func save(credential: CredentialEntity) throws {
    try realm.write { realm.add(credential, update: .modified) }
  }
}
