import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITEntities

// MARK: - PresentationEntityTests

@MainActor
@Suite(.container)
struct PresentationEntityTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    Container.shared.currentDate.register { Self.now }
    realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())
  }

  // MARK: Internal

  @Test
  func init_storesTheVerifierAndStateAtTheCurrentDate() {
    let presentation = PresentationEntity(verifierDid: Self.verifierDid, state: .declined)

    #expect(presentation.verifierDid == Self.verifierDid)
    #expect(presentation.state == .declined)
    #expect(presentation.createdAt == Self.now)
  }

  @Test(arguments: [BatchItemEntity.StatusListState.valid, .suspended, .revoked, .unknown])
  func batchItemPresentation_snapshotsTheStatusOfTheItem(state: BatchItemEntity.StatusListState) {
    let item = BatchItemEntity.Mock.create(statusListState: state)

    let entry = BatchItemPresentationEntity(item)

    #expect(entry.batchItem == item)
    #expect(entry.statusListState == state)
    #expect(entry.createdAt == Self.now)
  }

  @Test
  func batchItemPresentation_keepsItsSnapshotWhenTheItemStatusChanges() throws {
    let item = BatchItemEntity.Mock.create(statusListState: .valid)
    let presentation = PresentationEntity.Mock.create(batchItems: [BatchItemPresentationEntity(item)])
    try realm.write { realm.add(presentation) }

    try realm.write { item.statusListState = .revoked }

    #expect(presentation.batchItems.first?.statusListState == .valid)
  }

  @Test
  func delete_keepsTheItemsAndMedia() throws {
    let item = BatchItemEntity.Mock.create()
    let media = MediaEntity(data: Data("request object".utf8), type: .authorizationRequest, mimeType: nil)
    let mediaHash = media.contentHash
    let itemId = item.id
    let presentation = PresentationEntity.Mock.create(batchItems: [BatchItemPresentationEntity(item)], media: [media])
    try realm.write { realm.add(presentation) }

    try realm.write { realm.delete(presentation) }

    #expect(realm.objects(PresentationEntity.self).isEmpty)
    #expect(realm.object(ofType: BatchItemEntity.self, forPrimaryKey: itemId) != nil)
    #expect(realm.object(ofType: MediaEntity.self, forPrimaryKey: mediaHash) != nil)
  }

  @Test
  func media_linksBackToItsPresentations() throws {
    let media = MediaEntity(data: Data("request object".utf8), type: .authorizationRequest, mimeType: nil)
    let first = PresentationEntity.Mock.create(media: [media])
    let second = PresentationEntity.Mock.create(media: [media])
    try realm.write { realm.add([first, second]) }

    #expect(Set(media.presentations.map(\.id)) == [first.id, second.id])
  }

  // MARK: Private

  private static let now = Date(timeIntervalSince1970: 1_760_000_000)
  private static let verifierDid = "did:tdw:verifier"

  private let realm: Realm
}
