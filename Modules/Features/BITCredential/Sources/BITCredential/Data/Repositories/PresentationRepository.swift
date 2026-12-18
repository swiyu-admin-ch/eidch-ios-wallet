import BITCore
import BITEntities
import FactoryKit
import Foundation
import RealmSwift
import Spyable

// MARK: - PresentationRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol PresentationRepositoryProtocol: Sendable {

  func countPresentation(of batchItemIds: [UUID]) async throws
  func recordAcceptance(_ presentation: PresentationRecord) async throws
  func recordDecline(_ presentation: PresentationRecord) async throws

  func delete(_ id: UUID) async throws
}

// MARK: - PresentationRepositoryError

enum PresentationRepositoryError: String, AppError {
  case notFound = "PD000"
  case batchItemNotFound = "PD001"

  var failureReason: String? {
    switch self {
    case .notFound: "Presentation was not found locally"
    case .batchItemNotFound: "Presented batch item was not found locally"
    }
  }
}

// MARK: - PresentationRepository

struct PresentationRepository: PresentationRepositoryProtocol {

  // MARK: Internal

  func countPresentation(of batchItemIds: [UUID]) async throws {
    let items = try batchItems(withIds: batchItemIds)
    try database.write {
      for item in items {
        item.presentationCount += 1
      }
    }
  }

  func recordAcceptance(_ presentation: PresentationRecord) async throws {
    try record(presentation, state: .accepted)
  }

  func recordDecline(_ presentation: PresentationRecord) async throws {
    try record(presentation, state: .declined)
  }

  func delete(_ id: UUID) async throws {
    guard let entity = try database.get(PresentationEntity.self, forPrimaryKey: id) else {
      throw PresentationRepositoryError.notFound
    }
    let candidates = OrphanCandidates(entity)
    try database.write { realm in
      realm.delete(entity)
      candidates.deleteOrphans(in: realm)
    }
  }

  // MARK: Private

  @Injected(\.dataStore) private var database

  private func batchItems(withIds ids: [UUID]) throws -> [BatchItemEntity] {
    try ids.map { id in
      guard let item = try database.get(BatchItemEntity.self, forPrimaryKey: id) else {
        throw PresentationRepositoryError.batchItemNotFound
      }
      return item
    }
  }

  private func record(_ presentation: PresentationRecord, state: PresentationEntity.State) throws {
    let items = try batchItems(withIds: presentation.batchItemIds)
    try database.write { realm in
      let entity = PresentationEntity(id: presentation.id, verifierDid: presentation.verifierDid, state: state)
      entity.batchItems.append(objectsIn: items.map(BatchItemPresentationEntity.init))
      try entity.media.append(MediaEntity.validated(data: presentation.requestObject, type: .authorizationRequest, mimeType: MimeType.jwt.rawValue))
      // The statement is optional metadata: dropping it must not fail the record.
      if let statement = presentation.complianceStatement.flatMap({ try? MediaEntity.validated(data: $0, type: .nonComplianceTrustListStatement, mimeType: MimeType.jwt.rawValue) }) {
        entity.media.append(statement)
      }
      realm.add(entity, update: .modified)
    }
  }
}
