import BITCore
import BITCredentialShared
import BITEntities
import Combine
import FactoryKit
import Foundation
import RealmSwift

// MARK: - ActivityRepository

/// `CurrentValueSubject` is a Combine reference type that predates `Sendable`. The repository is
/// registered `.cached`, so the subject is deliberately shared, and Combine synchronises it internally.
struct ActivityRepository: ActivityRepositoryProtocol, @unchecked Sendable {

  // MARK: Internal

  let activityHistoryEnabledSubject = CurrentValueSubject<Bool, Never>(UserDefaults.standard.bool(forKey: activityHistoryEnabledKey))

  func getAll(for credentialId: UUID, limit: Int) async throws -> [ActivityRecord] {
    guard let credential = try database.get(CredentialEntity.self, forPrimaryKey: credentialId) else {
      throw ActivityRepositoryError.credentialNotFound
    }
    let batchIds = Array(credential.batches.map(\.id))
    let issuances = try Array(database.get(IssuanceEntity.self).filter("batch.id IN %@", batchIds)).compactMap(ActivityRecord.init)
    let presentations = credential.presentations.map(ActivityRecord.init)

    let records = (issuances + presentations).sorted { $0.createdAt > $1.createdAt }
    return Array(records.prefix(limit))
  }

  func getDetail(_ id: UUID) async throws -> ActivityDetailRecord {
    if let issuance = try database.get(IssuanceEntity.self, forPrimaryKey: id) {
      return try .issuance(IssuanceActivityRecord(issuance))
    }
    if let presentation = try database.get(PresentationEntity.self, forPrimaryKey: id) {
      return .presentation(PresentationActivityRecord(presentation))
    }
    throw ActivityRepositoryError.activityNotFound
  }

  func delete(_ id: UUID) async throws {
    if let issuance = try database.get(IssuanceEntity.self, forPrimaryKey: id) {
      let candidates = OrphanCandidates(issuance)
      try database.write { realm in
        realm.delete(issuance)
        candidates.deleteOrphans(in: realm)
      }
      return
    }
    guard let presentation = try database.get(PresentationEntity.self, forPrimaryKey: id) else {
      throw ActivityRepositoryError.activityNotFound
    }
    let candidates = OrphanCandidates(presentation)
    try database.write { realm in
      realm.delete(presentation)
      candidates.deleteOrphans(in: realm)
    }
  }

  func deleteAll() async throws {
    try database.write { realm in
      realm.delete(realm.objects(IssuanceEntity.self))
      realm.delete(realm.objects(PresentationEntity.self))
      OrphanCandidates.deleteActivityMediaOrphans(in: realm)
    }
  }

  func isActivityHistoryEnabled() throws -> Bool {
    UserDefaults.standard.bool(forKey: Self.activityHistoryEnabledKey)
  }

  func setActivityHistoryEnabled(_ isEnabled: Bool) throws {
    UserDefaults.standard.set(isEnabled, forKey: Self.activityHistoryEnabledKey)
    activityHistoryEnabledSubject.send(isEnabled)
  }

  // MARK: Private

  private static let activityHistoryEnabledKey = "isActivityHistoryEnabled"

  @Injected(\.dataStore) private var database
}

// MARK: - ActivityRepositoryError

enum ActivityRepositoryError: String, AppError {
  case credentialNotFound = "AC000"
  case activityNotFound = "AC001"
  case batchNotFound = "AC003"

  var failureReason: String? {
    switch self {
    case .credentialNotFound: "Credential was not found in database"
    case .activityNotFound: "Credential activity was not found in database"
    case .batchNotFound: "Batch of the issuance activity was not found in database"
    }
  }
}

// MARK: - ActivityRecord

extension ActivityRecord {

  fileprivate init?(_ issuance: IssuanceEntity) {
    guard let batch = issuance.batch else { return nil }
    self.init(id: issuance.id, type: .issuance, createdAt: issuance.createdAt, actor: .issuer(batchId: batch.id))
  }

  fileprivate init(_ presentation: PresentationEntity) {
    self.init(
      id: presentation.id,
      type: ActivityType(presentation.state),
      createdAt: presentation.createdAt,
      actor: .verifier(requestObject: presentation.media.data(of: .authorizationRequest)))
  }
}

// MARK: - IssuanceActivityRecord

extension IssuanceActivityRecord {

  fileprivate init(_ issuance: IssuanceEntity) throws {
    guard let batch = issuance.batch else { throw ActivityRepositoryError.batchNotFound }
    let credential = batch.credential.first
    let item = batch.displayItem
    self.init(
      id: issuance.id,
      createdAt: issuance.createdAt,
      batchId: batch.id,
      displayedItemId: item?.id,
      displayedItemPayload: item?.payload,
      status: batch.status(of: issuance.statusListState, at: issuance.createdAt),
      issuerDid: credential?.issuerDid ?? "",
      issuerUrl: credential?.issuerUrl,
      signedMetadataJwt: batch.media.signedMetadataJwt,
      ocaBundle: batch.media.data(of: .ocaBundle).flatMap { String(data: $0, encoding: .utf8) },
      complianceStatement: batch.media.data(of: .nonComplianceTrustListStatement))
  }
}

// MARK: - PresentationActivityRecord

extension PresentationActivityRecord {

  fileprivate init(_ presentation: PresentationEntity) {
    let presented = presentation.batchItems.first
    self.init(
      id: presentation.id,
      type: ActivityType(presentation.state),
      createdAt: presentation.createdAt,
      verifierDid: presentation.verifierDid,
      requestObject: presentation.media.data(of: .authorizationRequest),
      presentedItemId: presented?.batchItem?.id,
      status: presented.flatMap { presentedItem in
        presentedItem.batchItem?.batch.first.map { $0.status(of: presentedItem.statusListState, at: presentation.createdAt) }
      } ?? .unknown,
      issuerDid: presented?.batchItem?.batch.first?.credential.first?.issuerDid,
      complianceStatement: presentation.media.data(of: .nonComplianceTrustListStatement))
  }
}

// MARK: - ActivityType

extension ActivityType {
  fileprivate init(_ state: PresentationEntity.State) {
    self = switch state {
    case .accepted: .presentationAccepted
    case .declined: .presentationDeclined
    }
  }
}

// MARK: - MediaEntity

extension List<MediaEntity> {

  fileprivate var signedMetadataJwt: String? {
    guard let metadata = first(where: { $0.type == .issuerMetadata }), metadata.mimeType == MimeType.jwt.rawValue else { return nil }
    return String(data: metadata.data, encoding: .utf8)
  }

  fileprivate func data(of type: MediaEntity.MediaType) -> Data? {
    first { $0.type == type }?.data
  }
}
