import BITCore
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITCredential
@testable import BITEntities
@testable import BITTestingCore

// MARK: - PresentationRepositoryTests

@Suite(.container, .serialized)
struct PresentationRepositoryTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    Container.shared.currentDate.register { Self.now }

    let item = BatchItemEntity.Mock.create(statusListState: .valid)
    itemId = item.id
    _ = try CredentialEntity.Mock.create(batches: [BatchEntity.Mock.create(items: [item])])
    repository = PresentationRepository()
  }

  // MARK: Internal

  @Test
  func countPresentation_countsTheItemWithoutStoringAPresentation() async throws {
    try await repository.countPresentation(of: [itemId])

    #expect(try storedItem().presentationCount == 1)
    #expect(try database.get(PresentationEntity.self).isEmpty)
    #expect(try database.get(MediaEntity.self).isEmpty)
  }

  @Test
  func countPresentation_unknownItem_throwsAndCountsNothing() async throws {
    await #expect(throws: PresentationRepositoryError.batchItemNotFound) {
      try await repository.countPresentation(of: [itemId, UUID()])
    }

    #expect(try storedItem().presentationCount == 0)
  }

  @Test
  func recordAcceptance_storesThePresentationWithoutCountingTheItem() async throws {
    let accepted = record()
    try await repository.recordAcceptance(accepted)

    #expect(try storedItem().presentationCount == 0)
    let presentation = try #require(try database.get(PresentationEntity.self, forPrimaryKey: accepted.id))
    #expect(presentation.state == .accepted)
    #expect(presentation.verifierDid == Self.verifierDid)
    #expect(presentation.createdAt == Self.now)
    #expect(presentation.batchItems.map(\.batchItem?.id) == [itemId])
    #expect(presentation.batchItems.map(\.statusListState) == [.valid])
    #expect(presentation.batchItems.map(\.createdAt) == [Self.now])
    #expect(presentation.media.map(\.type) == [.authorizationRequest])
    #expect(presentation.media.map(\.data) == [Self.requestObject])
  }

  @Test
  func recordAcceptance_unknownItem_throwsAndWritesNothing() async throws {
    await #expect(throws: PresentationRepositoryError.batchItemNotFound) {
      try await repository.recordAcceptance(record(batchItemIds: [itemId, UUID()]))
    }

    #expect(try database.get(PresentationEntity.self).isEmpty)
  }

  @Test
  func recordAcceptance_freezesTheStatusOfTheItem() async throws {
    let accepted = record()
    try await repository.recordAcceptance(accepted)

    try database.write { try storedItem().statusListState = .revoked }

    let presentation = try #require(try database.get(PresentationEntity.self, forPrimaryKey: accepted.id))
    #expect(presentation.batchItems.map(\.statusListState) == [.valid])
  }

  @Test
  func recordAcceptance_sameRequestObjectTwice_storesItOnce() async throws {
    try await repository.recordAcceptance(record())
    try await repository.recordAcceptance(record())

    #expect(try database.get(PresentationEntity.self).count == 2)
    #expect(try database.get(MediaEntity.self).count == 1)
  }

  @Test
  func recordAcceptance_withComplianceStatement_storesItWithTheRequestObject() async throws {
    let accepted = record(complianceStatement: Self.statement)
    try await repository.recordAcceptance(accepted)

    let presentation = try #require(try database.get(PresentationEntity.self, forPrimaryKey: accepted.id))
    #expect(presentation.media.map(\.type) == [.authorizationRequest, .nonComplianceTrustListStatement])
    #expect(presentation.media.map(\.data) == [Self.requestObject, Self.statement])
    #expect(presentation.media.last?.mimeType == MimeType.jwt.rawValue)
  }

  @Test
  func recordAcceptance_sameComplianceStatementTwice_storesItOnce() async throws {
    try await repository.recordAcceptance(record(complianceStatement: Self.statement))
    try await repository.recordAcceptance(record(complianceStatement: Self.statement))

    #expect(try database.get(MediaEntity.self).filter { $0.type == .nonComplianceTrustListStatement }.count == 1)
  }

  @Test
  func recordAcceptance_statementTooLarge_recordsThePresentationWithoutIt() async throws {
    let accepted = record(complianceStatement: Self.tooLargeStatement)

    try await repository.recordAcceptance(accepted)

    let presentation = try #require(try database.get(PresentationEntity.self, forPrimaryKey: accepted.id))
    #expect(presentation.media.map(\.type) == [.authorizationRequest])
  }

  @Test
  func recordDecline_withComplianceStatement_storesIt() async throws {
    let declined = record(complianceStatement: Self.statement)
    try await repository.recordDecline(declined)

    let presentation = try #require(try database.get(PresentationEntity.self, forPrimaryKey: declined.id))
    #expect(presentation.media.map(\.type) == [.authorizationRequest, .nonComplianceTrustListStatement])
  }

  @Test
  func recordDecline_storesADeclinedPresentationWithoutCountingTheItem() async throws {
    let declined = record()
    try await repository.recordDecline(declined)

    #expect(try storedItem().presentationCount == 0)
    let presentation = try #require(try database.get(PresentationEntity.self, forPrimaryKey: declined.id))
    #expect(presentation.state == .declined)
    #expect(presentation.verifierDid == Self.verifierDid)
    #expect(presentation.batchItems.map(\.batchItem?.id) == [itemId])
    #expect(presentation.batchItems.map(\.statusListState) == [.valid])
    #expect(presentation.media.map(\.data) == [Self.requestObject])
  }

  @Test
  func delete_removesThePresentationAndItsOrphanedRequestObjectAndKeepsTheCount() async throws {
    let accepted = record()
    try await repository.countPresentation(of: accepted.batchItemIds)
    try await repository.recordAcceptance(accepted)

    try await repository.delete(accepted.id)

    #expect(try database.get(PresentationEntity.self).isEmpty)
    #expect(try database.get(MediaEntity.self).isEmpty)
    #expect(try storedItem().presentationCount == 1)
    #expect(try storedItem().batch.first?.credential.first != nil)
  }

  @Test
  func delete_removesTheOrphanedComplianceStatement() async throws {
    let accepted = record(complianceStatement: Self.statement)
    try await repository.recordAcceptance(accepted)

    try await repository.delete(accepted.id)

    #expect(try database.get(MediaEntity.self).isEmpty)
  }

  @Test
  func delete_keepsTheRequestObjectOfAnotherPresentation() async throws {
    let accepted = record()
    try await repository.recordAcceptance(accepted)
    let declined = record()
    try await repository.recordDecline(declined)

    try await repository.delete(accepted.id)

    #expect(try database.get(PresentationEntity.self).map(\.id) == [declined.id])
    #expect(try database.get(MediaEntity.self).map(\.data) == [Self.requestObject])
  }

  @Test
  func delete_keepsMediaTheCredentialStillLinks() async throws {
    let batchMedia = MediaEntity(data: Self.requestObject, type: .ocaBundle, mimeType: nil)
    try database.write { realm in
      try storedItem().batch.first?.media.append(realm.create(MediaEntity.self, value: batchMedia, update: .modified))
    }
    let accepted = record()
    try await repository.recordAcceptance(accepted)

    try await repository.delete(accepted.id)

    #expect(try database.get(MediaEntity.self).count == 1)
  }

  @Test
  func delete_unknownPresentation_throwsNotFound() async throws {
    await #expect(throws: PresentationRepositoryError.notFound) {
      try await repository.delete(UUID())
    }
  }

  // MARK: Private

  private static let now = Date(timeIntervalSince1970: 1_760_000_000)
  private static let verifierDid = "did:tdw:verifier"
  private static let requestObject = Data("request object".utf8)
  private static let statement = Data("compliance statement".utf8)
  private static let tooLargeStatement = Data(count: RealmLimits.maximumBinarySize + 1)

  private let itemId: UUID
  private let repository: PresentationRepositoryProtocol

  private var database: RealmDataStoreProtocol {
    Container.shared.dataStore()
  }

  private func record(batchItemIds: [UUID]? = nil, complianceStatement: Data? = nil) -> PresentationRecord {
    PresentationRecord(
      verifierDid: Self.verifierDid,
      batchItemIds: batchItemIds ?? [itemId],
      requestObject: Self.requestObject,
      complianceStatement: complianceStatement)
  }

  private func storedItem() throws -> BatchItemEntity {
    try #require(try database.get(BatchItemEntity.self, forPrimaryKey: itemId))
  }
}
