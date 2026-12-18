import BITCore
import BITCredentialShared
import BITEntities
import BITVault
import FactoryKit
import Foundation
import RealmSwift
import Spyable

// MARK: - CredentialRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol CredentialRepositoryProtocol: Sendable {

  func count() throws -> Int
  func delete(_ id: UUID, deleteKeyPairs: Bool) async throws
  func get(id: UUID) async throws -> CredentialProtocol
  func getAll() async throws -> [any CredentialProtocol]
  func getIssuanceSummary(id: UUID) async throws -> CredentialIssuanceSummary

  // MARK: Verifiable Credential

  func getAllVerifiableCredentials() async throws -> [VerifiableCredential]
  func getAllAcceptedVerifiableCredentials() async throws -> [VerifiableCredential]

  @discardableResult
  func create(verifiableCredential: VerifiableCredential) async throws -> VerifiableCredential

  @discardableResult
  func accept(credentialId: UUID, recordsHistory: Bool, complianceStatement: Data?) async throws -> VerifiableCredential

  @discardableResult
  func updateStatuses(_ statuses: [UUID: CredentialStatus], credentialId: UUID) async throws -> VerifiableCredential

  @discardableResult
  func recordExpiry(at validUntil: Date, bundleItemId: UUID, credentialId: UUID) async throws -> VerifiableCredential

  func recordRefreshAttempt(credentialId: UUID, at date: Date) async throws

  @discardableResult
  func applyRefresh(_ credential: VerifiableCredential) async throws -> VerifiableCredential

  func releaseOlderBatchKeys(credentialId: UUID) async throws

  // MARK: Deferred Credential

  func create(deferredCredential: DeferredCredential) async throws

  func create(deferredCredential: DeferredCredential, linkedToEIDRequestCaseWithId caseId: String) async throws

  func updatePendingDeferred(_ credential: DeferredCredential) async throws

  func updateProgressionState(_ state: DeferredCredential.ProgressionState, deferredCredentialId: UUID) async throws

  @discardableResult
  func markDeferredAsIssued(id deferredCredentialId: UUID, with issuedCredential: VerifiableCredential) async throws -> VerifiableCredential

  func getAllDeferredCredentials() async throws -> [DeferredCredential]
}

extension CredentialRepositoryProtocol {
  public func delete(_ id: UUID) async throws {
    try await delete(id, deleteKeyPairs: true)
  }
}

// MARK: - CredentialRepositoryError

enum CredentialRepositoryError: String, AppError {
  case notFound = "CR000"
  case unsupportedCredential = "CR001"
  case bundleItemNotFound = "CR002"
  case eIDRequestCaseNotFound = "CR003"

  var failureReason: String? {
    switch self {
    case .notFound: "Credential was not found locally"
    case .unsupportedCredential: "Credential type is not verifiable or deferred"
    case .bundleItemNotFound: "Bundle item was not found in the stored credential"
    case .eIDRequestCaseNotFound: "e-ID request case to link the credential to was not found locally"
    }
  }
}

// MARK: - CredentialRepository

struct CredentialRepository: CredentialRepositoryProtocol {

  // MARK: Internal

  @Injected(\.dataStore) var database
  @Injected(\.keyManager) var keyManager: KeyManagerProtocol

  func get(id: UUID) async throws -> CredentialProtocol {
    try await credential(of: getEntity(id))
  }

  func getIssuanceSummary(id: UUID) async throws -> CredentialIssuanceSummary {
    let entity = try await getEntity(id)
    guard let summary = CredentialIssuanceSummary(entity) else {
      throw CredentialRepositoryError.unsupportedCredential
    }
    return summary
  }

  func delete(_ id: UUID, deleteKeyPairs: Bool = true) async throws {
    let entity = try await getEntity(id)
    let candidates = OrphanCandidates(entity)
    let keyBindings = entity.ownedKeyBindings
    let keychainKeys = keyBindings.keychainKeys
    let activities = Array(entity.activities)

    try database.write { realm in
      database.delete(activities, in: realm)
      cascadeDelete(entity, deleting: keyBindings, in: realm)
      candidates.deleteOrphans(in: realm)
    }
    if deleteKeyPairs {
      deleteKeychainKeys(keychainKeys)
    }
  }

  func getAll() async throws -> [any CredentialProtocol] {
    try database
      .get(CredentialEntity.self)
      .map { try credential(of: $0) }
      .sortedByDisplayOrder(using: \.self)
  }

  func getEntity(_ id: UUID) async throws -> CredentialEntity {
    let results = try database.get(CredentialEntity.self, forPrimaryKey: id)
    guard let entity = results else { throw CredentialRepositoryError.notFound }
    return entity
  }

  func deleteKeychainKeys(_ keychainKeys: [KeychainKey]) {
    for key in keychainKeys {
      try? keyManager.deleteKeyPair(withIdentifier: key.alias, algorithm: key.algorithm)
    }
  }

  func updateAuthentication(of entity: CredentialEntity, with authentication: CredentialAuthentication, in realm: Realm) throws {
    let authenticationEntity = entity.authentication ?? CredentialAuthenticationEntity()
    authenticationEntity.accessToken = authentication.accessToken
    authenticationEntity.tokenType = authentication.tokenType.rawValue
    authenticationEntity.refreshToken = authentication.refreshToken
    if authenticationEntity.dpopKeyBinding?.id != authentication.dpopBinding?.id {
      authenticationEntity.dpopKeyBinding = try authentication.dpopBinding.map { try KeyBindingEntity($0).saved(in: realm) }
    }
    entity.authentication = authenticationEntity
  }

  // MARK: Private

  private func credential(of entity: CredentialEntity) throws -> any CredentialProtocol {
    if let verifiableCredential = try? VerifiableCredential(entity) {
      return verifiableCredential
    }

    if let deferredCredential = try? DeferredCredential(entity) {
      return deferredCredential
    }

    throw CredentialRepositoryError.unsupportedCredential
  }

  private func cascadeDelete(_ entity: CredentialEntity, deleting keyBindings: [KeyBindingEntity], in realm: Realm) {
    let batches = Array(entity.batches)
    let items = batches.flatMap(\.items)
    let issuances = realm.objects(IssuanceEntity.self).filter("batch.id IN %@", batches.map(\.id))

    deletePresentations(of: entity, in: realm)
    realm.delete(issuances)
    realm.delete(keyBindings)
    realm.delete(items)
    realm.delete(batches)
    realm.delete(entity)
  }

  private func deletePresentations(of entity: CredentialEntity, in realm: Realm) {
    let itemIds = Set(entity.batches.flatMap { $0.items.map(\.id) })
    for presentation in entity.presentations {
      for index in presentation.batchItems.indices.reversed() where presentation.batchItems[index].batchItem.map({ itemIds.contains($0.id) }) ?? true {
        presentation.batchItems.remove(at: index)
      }
      if presentation.batchItems.isEmpty {
        realm.delete(presentation)
      }
    }
  }
}
