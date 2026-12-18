import BITCore
import BITCrypto
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITAnyCredentialFormat
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITEntities
@testable import BITJWT
@testable import BITSdJWT
@testable import BITTestingCore
@testable import BITVault

// MARK: - CredentialRepositoryTest + KeyRelease

extension CredentialRepositoryTest {

  // MARK: Internal

  @Test
  func applyRefresh_validBatch_keepsThePreviousItemsAndReleasesOnlyTheirKeys() async throws {
    let previousKeyBindings = makeHardwareKeyBindings(count: 2)
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: previousKeyBindings.map { BundleItem(payload: Data("previous".utf8), keyBinding: $0) },
      createdAt: Date(timeIntervalSince1970: 1_000)))
    let refreshedKeyBindings = makeHardwareKeyBindings(count: 2)
    let refreshedCredential = makeVerifiableCredential(
      id: credential.id,
      bundleItems: refreshedKeyBindings.map { BundleItem(payload: Data("refreshed".utf8), keyBinding: $0) },
      createdAt: credential.createdAt,
      refreshedAt: Date(timeIntervalSince1970: 2_000))

    let stored = try await repository.applyRefresh(refreshedCredential)

    #expect(stored.bundleItems.compactMap(\.keyBinding?.id) == refreshedKeyBindings.map(\.id))
    #expect(stored.refreshedAt == Date(timeIntervalSince1970: 2_000))
    let entity = try #require(try Container.shared.dataStore().get(CredentialEntity.self, forPrimaryKey: credential.id))
    #expect(entity.batches.count == 2)
    let previousItems = Array(entity.batches[0].items)
    #expect(previousItems.compactMap(\.payload) == Array(repeating: Data("previous".utf8), count: 2))
    #expect(previousItems.allSatisfy { $0.keyBinding == nil })
    let storedKeyBindingIds = try Set(Container.shared.dataStore().get(KeyBindingEntity.self).map(\.id))
    #expect(storedKeyBindingIds == Set(refreshedKeyBindings.map(\.id)))
    let deletedIdentifiers = Set(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmReceivedInvocations.map(\.identifier))
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 2)
    #expect(deletedIdentifiers == Set(previousKeyBindings.map(\.id.uuidString)))
  }

  @Test
  func applyRefresh_backgroundRefresh_presentsTheNewBatchAndKeepsTheUserRefreshDate() async throws {
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: [BundleItem(payload: Data("previous".utf8))],
      createdAt: Date(timeIntervalSince1970: 1_000)))
    let refreshedItem = BundleItem(payload: Data("refreshed".utf8))
    var refreshedCredential = makeVerifiableCredential(
      id: credential.id,
      bundleItems: [refreshedItem],
      createdAt: credential.createdAt)
    refreshedCredential.lastRefreshAttemptAt = Date(timeIntervalSince1970: 3_000)

    let stored = try await repository.applyRefresh(refreshedCredential)

    #expect(stored.refreshedAt == nil)
    #expect(stored.nextPresentableBundleItemId == refreshedItem.id)
    let entity = try #require(try Container.shared.dataStore().get(CredentialEntity.self, forPrimaryKey: credential.id))
    #expect(entity.batches.map(\.createdAt) == [Date(timeIntervalSince1970: 1_000), Date(timeIntervalSince1970: 3_000)])
  }

  @Test
  func applyRefresh_notYetValidBatch_releasesThePreviousKeysOnceItBecomesActive() async throws {
    let previousKeyBindings = makeHardwareKeyBindings(count: 2)
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: previousKeyBindings.map { BundleItem(payload: Data("previous".utf8), keyBinding: $0) },
      createdAt: Date(timeIntervalSince1970: 1_000)))
    let refreshedKeyBindings = makeHardwareKeyBindings(count: 2)
    var refreshedCredential = makeVerifiableCredential(
      id: credential.id,
      bundleItems: refreshedKeyBindings.map { BundleItem(payload: Data("refreshed".utf8), keyBinding: $0) },
      createdAt: credential.createdAt,
      refreshedAt: Date(timeIntervalSince1970: 2_000))
    let validFrom = Date().addingTimeInterval(86400)
    refreshedCredential.validFrom = validFrom

    _ = try await repository.applyRefresh(refreshedCredential)
    try await repository.releaseOlderBatchKeys(credentialId: credential.id)

    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 0)
    let keyBindingIdsBeforeActivation = try Set(Container.shared.dataStore().get(KeyBindingEntity.self).map(\.id))
    #expect(keyBindingIdsBeforeActivation == Set((previousKeyBindings + refreshedKeyBindings).map(\.id)))

    Container.shared.currentDate.register { validFrom.addingTimeInterval(1) }
    try await repository.releaseOlderBatchKeys(credentialId: credential.id)
    try await repository.releaseOlderBatchKeys(credentialId: credential.id)

    let deletedIdentifiers = Set(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmReceivedInvocations.map(\.identifier))
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 2)
    #expect(deletedIdentifiers == Set(previousKeyBindings.map(\.id.uuidString)))
    let keyBindingIdsAfterActivation = try Set(Container.shared.dataStore().get(KeyBindingEntity.self).map(\.id))
    #expect(keyBindingIdsAfterActivation == Set(refreshedKeyBindings.map(\.id)))
    let entity = try #require(try Container.shared.dataStore().get(CredentialEntity.self, forPrimaryKey: credential.id))
    #expect(entity.batches.map(\.items.count) == [2, 2])
  }

  @Test
  func applyRefresh_notYetValidBatch_keepsThePreviousBatchOnDisplayUntilItBecomesValid() async throws {
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: [BundleItem(payload: Data("previous".utf8))],
      createdAt: Date(timeIntervalSince1970: 1_000)))
    let validFrom = Date().addingTimeInterval(86400)

    let stored = try await repository.applyRefresh(makeNotYetValidRefresh(
      of: credential,
      payload: "refreshed",
      keyBindings: [],
      validFrom: validFrom))

    #expect(stored.bundleItems.map(\.payload) == [Data("previous".utf8)])
    #expect(stored.hasNotYetValidBatch)
    Container.shared.currentDate.register { validFrom.addingTimeInterval(1) }
    let activated = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    #expect(activated.bundleItems.map(\.payload) == [Data("refreshed".utf8)])
    #expect(!activated.hasNotYetValidBatch)
  }

  @Test
  func applyRefresh_notYetValidBatchWhileAnotherOneWaits_replacesTheWaitingBatch() async throws {
    let previousKeyBindings = makeHardwareKeyBindings(count: 2)
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: previousKeyBindings.map { BundleItem(payload: Data("previous".utf8), keyBinding: $0) },
      createdAt: Date(timeIntervalSince1970: 1_000)))
    let waitingKeyBindings = makeHardwareKeyBindings(count: 2)
    let replacingKeyBindings = makeHardwareKeyBindings(count: 2)
    let validFrom = Date().addingTimeInterval(86400)
    _ = try await repository.applyRefresh(makeNotYetValidRefresh(
      of: credential,
      payload: "waiting",
      keyBindings: waitingKeyBindings,
      validFrom: validFrom))

    let stored = try await repository.applyRefresh(makeNotYetValidRefresh(
      of: credential,
      payload: "replacing",
      keyBindings: replacingKeyBindings,
      validFrom: validFrom))

    #expect(stored.bundleItems.map(\.payload) == Array(repeating: Data("previous".utf8), count: 2))
    let database = Container.shared.dataStore()
    let entity = try #require(try database.get(CredentialEntity.self, forPrimaryKey: credential.id))
    #expect(entity.batches.map { $0.items.compactMap(\.payload) } == [
      Array(repeating: Data("previous".utf8), count: 2),
      Array(repeating: Data("replacing".utf8), count: 2),
    ])
    #expect(try database.get(BatchEntity.self).count == 2)
    #expect(try database.get(BatchItemEntity.self).count == 4)
    let storedKeyBindingIds = try Set(database.get(KeyBindingEntity.self).map(\.id))
    #expect(storedKeyBindingIds == Set((previousKeyBindings + replacingKeyBindings).map(\.id)))
    let deletedIdentifiers = Set(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmReceivedInvocations.map(\.identifier))
    #expect(deletedIdentifiers == Set(waitingKeyBindings.map(\.id.uuidString)))
  }

  @Test
  func applyRefresh_validBatchWhileAnotherOneWaits_keepsTheWaitingBatch() async throws {
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: [BundleItem(payload: Data("previous".utf8))],
      createdAt: Date(timeIntervalSince1970: 1_000)))
    _ = try await repository.applyRefresh(makeNotYetValidRefresh(
      of: credential,
      payload: "waiting",
      keyBindings: [],
      validFrom: Date().addingTimeInterval(86400)))
    let validRefresh = makeVerifiableCredential(
      id: credential.id,
      bundleItems: [BundleItem(payload: Data("valid".utf8))],
      createdAt: credential.createdAt)

    _ = try await repository.applyRefresh(validRefresh)

    let entity = try #require(try Container.shared.dataStore().get(CredentialEntity.self, forPrimaryKey: credential.id))
    #expect(entity.batches.map { $0.items.compactMap(\.payload) } == [[Data("previous".utf8)], [Data("waiting".utf8)], [Data("valid".utf8)]])
  }

  @Test
  func applyRefresh_notYetValidBatchWhileTheIssuedOneIsNotYetValid_keepsTheIssuedBatch() async throws {
    var issued = makeVerifiableCredential(
      bundleItems: [BundleItem(payload: Data("issued".utf8))],
      progressionState: .unaccepted,
      createdAt: Date(timeIntervalSince1970: 1_000))
    issued.validFrom = Date().addingTimeInterval(86400)
    let credential = try await repository.create(verifiableCredential: issued)
    _ = try await repository.accept(credentialId: credential.id, recordsHistory: true, complianceStatement: nil)

    _ = try await repository.applyRefresh(makeNotYetValidRefresh(
      of: credential,
      payload: "refreshed",
      keyBindings: [],
      validFrom: Date().addingTimeInterval(2 * 86400)))

    let entity = try #require(try Container.shared.dataStore().get(CredentialEntity.self, forPrimaryKey: credential.id))
    #expect(entity.batches.map { $0.items.compactMap(\.payload) } == [[Data("issued".utf8)], [Data("refreshed".utf8)]])
  }

  @Test
  func applyRefresh_notYetValidBatchWhileTheIssuedOneWaitsWithoutIssuance_keepsTheIssuedBatch() async throws {
    var issued = makeVerifiableCredential(
      bundleItems: [BundleItem(payload: Data("issued".utf8))],
      progressionState: .unaccepted,
      createdAt: Date(timeIntervalSince1970: 1_000))
    issued.validFrom = Date().addingTimeInterval(86400)
    let credential = try await repository.create(verifiableCredential: issued)
    _ = try await repository.accept(credentialId: credential.id, recordsHistory: false, complianceStatement: nil)

    _ = try await repository.applyRefresh(makeNotYetValidRefresh(
      of: credential,
      payload: "refreshed",
      keyBindings: [],
      validFrom: Date().addingTimeInterval(2 * 86400)))
    _ = try await repository.applyRefresh(makeNotYetValidRefresh(
      of: credential,
      payload: "replacing",
      keyBindings: [],
      validFrom: Date().addingTimeInterval(3 * 86400)))

    let database = Container.shared.dataStore()
    let entity = try #require(try database.get(CredentialEntity.self, forPrimaryKey: credential.id))
    #expect(try database.get(IssuanceEntity.self).isEmpty)
    #expect(entity.batches.map { $0.items.compactMap(\.payload) } == [[Data("issued".utf8)], [Data("replacing".utf8)]])
  }

  @Test
  func applyRefresh_withoutMedia_doesNotCopyTheComplianceStatement() async throws {
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: [BundleItem(payload: Data("previous".utf8))],
      progressionState: .unaccepted,
      createdAt: Date(timeIntervalSince1970: 1_000)))
    _ = try await repository.accept(credentialId: credential.id, recordsHistory: true, complianceStatement: Data("statement".utf8))
    let refreshed = makeVerifiableCredential(
      id: credential.id,
      bundleItems: [BundleItem(payload: Data("refreshed".utf8))],
      createdAt: credential.createdAt,
      refreshedAt: Date(timeIntervalSince1970: 2_000))

    _ = try await repository.applyRefresh(refreshed)

    let entity = try #require(try Container.shared.dataStore().get(CredentialEntity.self, forPrimaryKey: credential.id))
    #expect(entity.batches.map { $0.media.contains { $0.type == .nonComplianceTrustListStatement } } == [true, false])
  }

  @Test
  func applyRefresh_olderBatchKeyBindingReusedAsTheDPoPBinding_keepsItsKey() async throws {
    let sharedKeyBinding = makeHardwareKeyBindings(count: 1)[0]
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: [BundleItem(payload: Data("previous".utf8), keyBinding: sharedKeyBinding)],
      createdAt: Date(timeIntervalSince1970: 1_000)))
    var refreshedCredential = makeVerifiableCredential(
      id: credential.id,
      bundleItems: [BundleItem(payload: Data("refreshed".utf8), keyBinding: makeHardwareKeyBindings(count: 1)[0])],
      createdAt: credential.createdAt,
      refreshedAt: Date(timeIntervalSince1970: 2_000))
    refreshedCredential.authentication = CredentialAuthentication(
      accessToken: "new-token",
      tokenType: .dpop,
      dpopBinding: sharedKeyBinding)
    let database = Container.shared.dataStore()

    _ = try await repository.applyRefresh(refreshedCredential)
    try await repository.releaseOlderBatchKeys(credentialId: credential.id)

    let entity = try #require(try database.get(CredentialEntity.self, forPrimaryKey: credential.id))
    #expect(entity.batches[0].items[0].keyBinding?.id == sharedKeyBinding.id)
    #expect(try database.get(KeyBindingEntity.self, forPrimaryKey: sharedKeyBinding.id) != nil)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 0)
  }

  @Test
  func applyRefresh_replacedDPoPBinding_isDeletedWithItsKey() async throws {
    let previousDPoPBinding = makeHardwareKeyBindings(count: 1)[0]
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())], createdAt: Date(timeIntervalSince1970: 1_000))
    credential.authentication = CredentialAuthentication(accessToken: "access-token", tokenType: .dpop, dpopBinding: previousDPoPBinding)
    let created = try await repository.create(verifiableCredential: credential)
    var refreshedCredential = makeVerifiableCredential(
      id: created.id,
      bundleItems: [BundleItem(payload: Data("refreshed".utf8))],
      createdAt: created.createdAt,
      refreshedAt: Date(timeIntervalSince1970: 2_000))
    refreshedCredential.authentication = CredentialAuthentication(
      accessToken: "new-token",
      tokenType: .dpop,
      dpopBinding: makeHardwareKeyBindings(count: 1)[0])

    _ = try await repository.applyRefresh(refreshedCredential)

    #expect(try Container.shared.dataStore().get(KeyBindingEntity.self, forPrimaryKey: previousDPoPBinding.id) == nil)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 1)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmReceivedArguments?.identifier == previousDPoPBinding.id.uuidString)
  }

  @Test
  func updatePendingDeferred_replacedDPoPBinding_isDeletedWithItsKey() async throws {
    let previousDPoPBinding = makeHardwareKeyBindings(count: 1)[0]
    let keyBindings = makeHardwareKeyBindings(count: 1)
    let created = try await createAndRead(deferredCredential: DeferredCredential(
      transactionId: "tx-id",
      format: formatMock,
      issuerUrl: issuerUrl,
      keyBindings: keyBindings,
      authentication: CredentialAuthentication(accessToken: "access-token", tokenType: .dpop, dpopBinding: previousDPoPBinding)))

    try await repository.updatePendingDeferred(DeferredCredential(
      id: created.id,
      transactionId: created.transactionId,
      format: created.format,
      issuerUrl: created.issuerUrl,
      keyBindings: keyBindings,
      authentication: CredentialAuthentication(
        accessToken: "new-token",
        tokenType: .dpop,
        dpopBinding: makeHardwareKeyBindings(count: 1)[0])))

    #expect(try Container.shared.dataStore().get(KeyBindingEntity.self, forPrimaryKey: previousDPoPBinding.id) == nil)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 1)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmReceivedArguments?.identifier == previousDPoPBinding.id.uuidString)
  }

  @Test
  func markDeferredAsIssued_unmatchedPendingItem_isDeletedWithItsKey() async throws {
    let keyBindings = makeHardwareKeyBindings(count: 2)
    let deferred = try await createAndRead(deferredCredential: makeDeferredCredential(keyBindings: keyBindings))

    let completed = try await repository.markDeferredAsIssued(
      id: deferred.id,
      with: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data("issued".utf8), keyBinding: keyBindings[0])]))

    #expect(completed.bundleItems.compactMap(\.keyBinding?.id) == [keyBindings[0].id])
    #expect(try Container.shared.dataStore().get(KeyBindingEntity.self, forPrimaryKey: keyBindings[1].id) == nil)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 1)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmReceivedArguments?.identifier == keyBindings[1].id.uuidString)
  }

  // MARK: Private

  private func makeNotYetValidRefresh(
    of credential: VerifiableCredential,
    payload: String,
    keyBindings: [KeyBinding],
    validFrom: Date)
    -> VerifiableCredential
  {
    let bundleItems = keyBindings.isEmpty
      ? [BundleItem(payload: Data(payload.utf8))]
      : keyBindings.map { BundleItem(payload: Data(payload.utf8), keyBinding: $0) }
    var refreshed = makeVerifiableCredential(id: credential.id, bundleItems: bundleItems, createdAt: credential.createdAt)
    refreshed.validFrom = validFrom
    return refreshed
  }
}
