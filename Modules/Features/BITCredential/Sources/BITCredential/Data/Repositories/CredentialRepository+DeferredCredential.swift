import BITCredentialShared
import BITEntities
import FactoryKit
import Foundation
import RealmSwift

extension CredentialRepository {

  // MARK: Internal

  func create(deferredCredential: DeferredCredential) async throws {
    let entity = try CredentialEntity(deferredCredential)
    try database.write { realm in
      realm.add(entity, update: .modified)
    }
  }

  func create(deferredCredential: DeferredCredential, linkedToEIDRequestCaseWithId caseId: String) async throws {
    guard try database.get(EIDRequestCaseEntity.self, forPrimaryKey: caseId) != nil else {
      throw CredentialRepositoryError.eIDRequestCaseNotFound
    }
    let entity = try CredentialEntity(deferredCredential)
    try database.write { realm in
      guard let requestCase = realm.object(ofType: EIDRequestCaseEntity.self, forPrimaryKey: caseId) else {
        throw CredentialRepositoryError.eIDRequestCaseNotFound
      }
      realm.add(entity, update: .modified)
      requestCase.credential = entity
    }
  }

  func updatePendingDeferred(_ credential: DeferredCredential) async throws {
    let entity = try await getEntity(credential.id)
    guard let batch = entity.pendingBatch else {
      throw CredentialRepositoryError.unsupportedCredential
    }
    let candidates = OrphanCandidates(entity)
    let replacedDPoPBindings = entity.dpopKeyBindings(replacedBy: credential.authentication)
    let keychainKeys = replacedDPoPBindings.keychainKeys
    let media = try MediaEntity.entities(from: credential.media)
    try database.write { realm in
      batch.state = CredentialRules.batchState(for: credential.progressionState)
      batch.deferredPollingInterval = credential.progressionState == .invalid ? nil : credential.pollingInterval
      if !credential.media.isEmpty {
        batch.media.replaceWithSaved(media, in: realm)
      }
      entity.lastCredentialRequestAttemptAt = credential.polledAt
      if entity.issuerDid == nil {
        entity.issuerDid = credential.issuerDid
      }
      try updateAuthentication(of: entity, with: credential.authentication, in: realm)
      realm.delete(replacedDPoPBindings)
      candidates.deleteOrphans(in: realm)
    }
    deleteKeychainKeys(keychainKeys)
  }

  func updateProgressionState(_ state: DeferredCredential.ProgressionState, deferredCredentialId: UUID) async throws {
    let entity = try await getEntity(deferredCredentialId)
    guard let batch = entity.pendingBatch else {
      throw CredentialRepositoryError.unsupportedCredential
    }
    try database.write {
      batch.state = CredentialRules.batchState(for: state)
      if state == .invalid {
        batch.deferredPollingInterval = nil
      } else {
        batch.deferredPollingInterval = batch.deferredPollingInterval ?? DeferredCredential.defaultPollingInterval
        entity.lastCredentialRequestAttemptAt = Container.shared.currentDate()
      }
    }
  }

  func markDeferredAsIssued(id deferredCredentialId: UUID, with issuedCredential: VerifiableCredential) async throws -> VerifiableCredential {
    let entity = try await getEntity(deferredCredentialId)
    guard let batch = entity.pendingBatch else {
      throw CredentialRepositoryError.unsupportedCredential
    }
    let candidates = OrphanCandidates(entity)
    let match = DeferredItemsMatch(pendingItems: Array(batch.items), issuedItems: issuedCredential.bundleItems)
    let releasedKeyBindings = match.releasedKeyBindings
    let keychainKeys = releasedKeyBindings.keychainKeys
    let media = try MediaEntity.entities(from: issuedCredential.media)

    let issued = try database.write { realm in
      for (pendingItem, issuedItem) in match.matched {
        pendingItem.payload = issuedItem.payload
        pendingItem.statusListState = CredentialRules.statusListState(for: issuedItem.status) ?? .unknown
        pendingItem.createdAt = issuedCredential.createdAt
      }
      realm.delete(releasedKeyBindings)
      realm.delete(match.unmatchedPending)
      let newItems = try batchItems(for: match.unmatchedIssued, createdAt: issuedCredential.createdAt)
      batch.items.append(objectsIn: newItems.map { $0.saved(in: realm) })
      fillIssuedBatch(batch, with: issuedCredential, media: media, in: realm)
      batch.state = entity.issuedBatches.contains { $0.state == .accepted } ? .accepted : .notYetAccepted
      entity.issuerDid = issuedCredential.issuer
      entity.createdAt = issuedCredential.createdAt
      entity.lastCredentialRequestAttemptAt = nil
      detachEIDRequestCases(from: entity, in: realm)
      candidates.deleteOrphans(in: realm)
      return try VerifiableCredential(entity)
    }
    deleteKeychainKeys(keychainKeys)
    return issued
  }

  func getAllDeferredCredentials() async throws -> [DeferredCredential] {
    try database
      .get(CredentialEntity.self)
      .filter(\.isDeferred)
      .map(DeferredCredential.init)
      .sortedByDisplayOrder(using: \.self)
  }

  // MARK: Private

  private func batchItems(for issuedItems: [BundleItem], createdAt: Date) throws -> [BatchItemEntity] {
    try issuedItems.map { issuedItem in
      try BatchItemEntity(issuedItem, keyBinding: issuedItem.keyBinding.map { try KeyBindingEntity($0) }, createdAt: createdAt)
    }
  }

  private func fillIssuedBatch(_ batch: BatchEntity, with issuedCredential: VerifiableCredential, media: [MediaEntity], in realm: Realm) {
    batch.transactionId = nil
    batch.deferredPollingInterval = nil
    batch.format = BatchEntity.Format(issuedCredential.format)
    batch.validFrom = issuedCredential.validFrom
    batch.validUntil = issuedCredential.validUntil
    batch.createdAt = issuedCredential.createdAt
    if !issuedCredential.media.isEmpty {
      batch.media.replaceWithSaved(media, in: realm)
    }
  }

  private func detachEIDRequestCases(from entity: CredentialEntity, in realm: Realm) {
    for requestCase in realm.objects(EIDRequestCaseEntity.self).filter("credential.id == %@", entity.id) {
      requestCase.credential = nil
    }
  }
}
