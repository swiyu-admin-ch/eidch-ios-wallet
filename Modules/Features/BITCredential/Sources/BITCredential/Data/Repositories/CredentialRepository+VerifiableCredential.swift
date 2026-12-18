import BITCore
import BITCredentialShared
import BITEntities
import FactoryKit
import Foundation
import RealmSwift

extension CredentialRepository {

  // MARK: Internal

  func create(verifiableCredential: VerifiableCredential) async throws -> VerifiableCredential {
    let entity = try CredentialEntity(verifiableCredential)
    try database.write { realm in
      realm.add(entity, update: .modified)
    }
    return try await VerifiableCredential(getEntity(verifiableCredential.id))
  }

  func accept(credentialId: UUID, recordsHistory: Bool, complianceStatement: Data?) async throws -> VerifiableCredential {
    let entity = try await getEntity(credentialId)
    guard let displayBatch = entity.displayBatch() else {
      throw CredentialRepositoryError.unsupportedCredential
    }
    try database.write { realm in
      let unacceptedBatches = entity.unacceptedBatches
      for batch in unacceptedBatches {
        batch.state = .accepted
      }
      guard recordsHistory, !unacceptedBatches.isEmpty else { return }

      // The statement is optional metadata: dropping it must not fail the acceptance.
      if let statement = complianceStatement.flatMap({ try? MediaEntity.validated(data: $0, type: .nonComplianceTrustListStatement, mimeType: MimeType.jwt.rawValue) }) {
        displayBatch.media.append(statement.saved(in: realm))
      }
      realm.add(IssuanceEntity(batch: displayBatch, statusListState: displayBatch.displayItem?.statusListState ?? .unknown))
    }
    return try VerifiableCredential(entity)
  }

  func updateStatuses(_ statuses: [UUID: CredentialStatus], credentialId: UUID) async throws -> VerifiableCredential {
    let entity = try await getEntity(credentialId)
    let changes = try statuses.compactMap { bundleItemId, status -> (item: BatchItemEntity, state: BatchItemEntity.StatusListState)? in
      guard let item = entity.batchItem(withId: bundleItemId) else {
        throw CredentialRepositoryError.bundleItemNotFound
      }
      guard let state = CredentialRules.statusListState(for: status), state != item.statusListState else {
        return nil
      }
      return (item, state)
    }
    if !changes.isEmpty {
      try database.write {
        for change in changes {
          change.item.statusListState = change.state
        }
      }
    }
    return try VerifiableCredential(entity)
  }

  func recordExpiry(at validUntil: Date, bundleItemId: UUID, credentialId: UUID) async throws -> VerifiableCredential {
    let entity = try await getEntity(credentialId)
    guard let batch = entity.batches.first(where: { $0.items.contains { $0.id == bundleItemId } }) else {
      throw CredentialRepositoryError.bundleItemNotFound
    }
    if batch.validUntil.map({ validUntil < $0 }) ?? true {
      try database.write {
        batch.validUntil = validUntil
      }
    }
    return try VerifiableCredential(entity)
  }

  func recordRefreshAttempt(credentialId: UUID, at date: Date) async throws {
    let entity = try await getEntity(credentialId)
    guard entity.isVerifiable else {
      throw CredentialRepositoryError.unsupportedCredential
    }
    try database.write {
      entity.lastCredentialRequestAttemptAt = date
    }
  }

  func applyRefresh(_ credential: VerifiableCredential) async throws -> VerifiableCredential {
    let entity = try await getEntity(credential.id)
    guard entity.isVerifiable else {
      throw CredentialRepositoryError.unsupportedCredential
    }
    let candidates = OrphanCandidates(entity)
    let previousMedia = entity.displayBatch().map { $0.media.filter { $0.type != .nonComplianceTrustListStatement } } ?? []
    let replacedDPoPBindings = entity.dpopKeyBindings(replacedBy: credential.authentication)
    let keychainKeys = replacedDPoPBindings.keychainKeys
    let batch = try BatchEntity(credential, createdAt: credential.lastRefreshAttemptAt ?? Container.shared.currentDate())
    if credential.media.isEmpty {
      batch.media.append(objectsIn: previousMedia)
    }
    let (refreshed, replacedBatchKeychainKeys) = try database.write { realm in
      let replacedBatches = entity.notYetValidBatches(replacedBy: batch)
      let replacedBatchKeyBindings = entity.keyBindings(onlyUsedBy: replacedBatches)
      let replacedBatchKeychainKeys = replacedBatchKeyBindings.keychainKeys
      entity.batches.append(batch.saved(in: realm))
      entity.issuerDid = credential.issuer
      entity.lastCredentialRequestAttemptAt = credential.lastRefreshAttemptAt
      entity.refreshedAt = credential.refreshedAt
      try updateAuthentication(of: entity, with: credential.authentication, in: realm)
      realm.delete(replacedDPoPBindings)
      realm.delete(replacedBatchKeyBindings)
      realm.delete(replacedBatches.flatMap(\.items))
      realm.delete(replacedBatches)
      candidates.deleteOrphans(in: realm)
      return try (VerifiableCredential(entity), replacedBatchKeychainKeys)
    }
    deleteKeychainKeys(keychainKeys + replacedBatchKeychainKeys)
    try? releaseOlderBatchKeys(of: entity)
    return refreshed
  }

  func releaseOlderBatchKeys(credentialId: UUID) async throws {
    try await releaseOlderBatchKeys(of: getEntity(credentialId))
  }

  func getAllVerifiableCredentials() async throws -> [VerifiableCredential] {
    try database
      .get(CredentialEntity.self)
      .filter(\.isVerifiable)
      .map(VerifiableCredential.init)
      .sortedByDisplayOrder(using: \.self)
  }

  func getAllAcceptedVerifiableCredentials() async throws -> [VerifiableCredential] {
    try await getAllVerifiableCredentials().filter { $0.progressionState == .accepted }
  }

  func count() throws -> Int {
    try database.get(CredentialEntity.self)
      .filter(\.isVerifiable)
      .count
  }

  // MARK: Private

  private func releaseOlderBatchKeys(of entity: CredentialEntity) throws {
    let keyBindings = entity.olderBatchKeyBindings()
    guard !keyBindings.isEmpty else { return }

    let keychainKeys = keyBindings.keychainKeys
    try database.write { realm in
      realm.delete(keyBindings)
    }
    deleteKeychainKeys(keychainKeys)
  }
}
