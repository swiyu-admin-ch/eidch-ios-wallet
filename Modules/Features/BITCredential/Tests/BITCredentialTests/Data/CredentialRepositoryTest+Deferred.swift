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

// MARK: - CredentialRepositoryTest + Deferred

extension CredentialRepositoryTest {

  @Test
  func createDeferredCredential() async throws {
    let credential = DeferredCredential.Mock.sample

    try await repository.create(deferredCredential: credential)

    #expect(try await storedDeferredCredential(id: credential.id) == credential)
  }

  @Test
  func createDeferredCredential_storesTheIssuerDid() async throws {
    var deferred = makeDeferredCredential(keyBindings: makeHardwareKeyBindings(count: 1))
    deferred.issuerDid = "did:tdw:issuer"

    let created = try await createAndRead(deferredCredential: deferred)

    let stored = try #require(try Container.shared.dataStore().get(CredentialEntity.self, forPrimaryKey: created.id))
    #expect(stored.issuerDid == "did:tdw:issuer")
  }

  @Test
  func updatePendingDeferred_storedWithoutIssuerDid_storesThePolledIssuerDid() async throws {
    var polled = try await createAndRead(deferredCredential: makeDeferredCredential(keyBindings: makeHardwareKeyBindings(count: 1)))
    polled.issuerDid = "did:tdw:issuer"

    try await repository.updatePendingDeferred(polled)

    let stored = try #require(try Container.shared.dataStore().get(CredentialEntity.self, forPrimaryKey: polled.id))
    #expect(stored.issuerDid == "did:tdw:issuer")
  }

  @Test
  func updatePendingDeferred_storedIssuerDid_keepsIt() async throws {
    var deferred = makeDeferredCredential(keyBindings: makeHardwareKeyBindings(count: 1))
    deferred.issuerDid = "did:tdw:stored"
    var polled = try await createAndRead(deferredCredential: deferred)
    polled.issuerDid = "did:tdw:polled"

    try await repository.updatePendingDeferred(polled)

    let stored = try #require(try Container.shared.dataStore().get(CredentialEntity.self, forPrimaryKey: polled.id))
    #expect(stored.issuerDid == "did:tdw:stored")
  }

  @Test
  func updatePendingDeferred_storesThePollingFields() async throws {
    var credential = try await createAndRead(deferredCredential: .Mock.sample)
    credential.polledAt = Date(timeIntervalSince1970: 1_234_567)
    credential.pollingInterval = 1000

    try await repository.updatePendingDeferred(credential)
    let updated = try await storedDeferredCredential(id: credential.id)

    #expect(updated.polledAt?.timeIntervalSince1970 == 1_234_567)
    #expect(updated.pollingInterval == 1000)
  }

  @Test
  func createDeferredCredential_linkedToAnEIDRequestCase_linksItInTheSameWrite() async throws {
    let database = Container.shared.dataStore()
    let requestCase = EIDRequestCaseEntity()
    requestCase.id = "case-id"
    try database.save(requestCase)

    let deferred = makeDeferredCredential(keyBindings: makeHardwareKeyBindings(count: 1))

    try await repository.create(deferredCredential: deferred, linkedToEIDRequestCaseWithId: "case-id")

    let storedCase = try #require(try database.get(EIDRequestCaseEntity.self, forPrimaryKey: "case-id"))
    #expect(storedCase.credential?.id == deferred.id)
  }

  @Test
  func createDeferredCredential_linkedToAMissingEIDRequestCase_throwsAndStoresNothing() async throws {
    await #expect(throws: CredentialRepositoryError.eIDRequestCaseNotFound) {
      try await repository.create(
        deferredCredential: makeDeferredCredential(keyBindings: makeHardwareKeyBindings(count: 1)),
        linkedToEIDRequestCaseWithId: "missing-case-id")
    }
    #expect(try Container.shared.dataStore().get(CredentialEntity.self).isEmpty)
  }

  @Test
  func updatePendingDeferred_credentialWithoutMedia_keepsTheStoredMedia() async throws {
    var deferred = makeDeferredCredential(keyBindings: makeHardwareKeyBindings(count: 1))
    deferred.media = [CredentialMedia(kind: .identityTrustStatement, mimeType: MimeType.jwt.rawValue, data: Data("trust statement".utf8))]
    var readBack = try await createAndRead(deferredCredential: deferred)
    readBack.polledAt = Date(timeIntervalSince1970: 1_234_567)

    try await repository.updatePendingDeferred(readBack)

    #expect(try Container.shared.dataStore().get(MediaEntity.self).map(\.type) == [.identityTrustStatement])
  }

  @Test
  func updatePendingDeferred_credentialWithMedia_replacesTheStoredMedia() async throws {
    var deferred = makeDeferredCredential(keyBindings: makeHardwareKeyBindings(count: 1))
    deferred.media = [CredentialMedia(kind: .identityTrustStatement, mimeType: MimeType.jwt.rawValue, data: Data("trust statement".utf8))]
    var polled = try await createAndRead(deferredCredential: deferred)
    polled.media = [CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data("polled bundle".utf8))]

    try await repository.updatePendingDeferred(polled)
    let updated = try await storedDeferredCredential(id: polled.id)

    #expect(updated.media.map(\.kind) == [.ocaBundle])
  }

  @Test
  func updateProgressionState_storesTheState() async throws {
    let credential = try await createAndRead(deferredCredential: .Mock.sample)

    try await repository.updateProgressionState(.invalid, deferredCredentialId: credential.id)

    let stored = try #require(try await repository.get(id: credential.id) as? DeferredCredential)
    #expect(stored.progressionState == .invalid)
  }

  @Test
  func updatePendingDeferred_keepsTheCreationDate() async throws {
    let created = try await createAndRead(deferredCredential: .Mock.sample)
    var polled = created
    polled.polledAt = Date(timeIntervalSince1970: 1_234_567)

    try await repository.updatePendingDeferred(DeferredCredential(
      id: created.id,
      transactionId: created.transactionId,
      createdAt: Date(),
      format: created.format,
      issuerUrl: created.issuerUrl,
      selectedConfigurationId: created.selectedConfigurationId,
      pollingInterval: polled.pollingInterval,
      keyBindings: created.keyBindings,
      polledAt: polled.polledAt,
      authentication: created.authentication))

    let updated = try await storedDeferredCredential(id: created.id)
    #expect(updated.createdAt == created.createdAt)
  }

  @Test(arguments: [DeferredCredential.ProgressionState.issuanceFailed, .walletError])
  func updateProgressionState_failure_storesTheStateRecordsTheAttemptAndKeepsPolling(state: DeferredCredential.ProgressionState) async throws {
    let now = Date(timeIntervalSince1970: 1_760_000_000)
    Container.shared.currentDate.register { now }
    let credential = try await createAndRead(deferredCredential: .Mock.sample)

    try await repository.updateProgressionState(state, deferredCredentialId: credential.id)

    let stored = try #require(try await repository.get(id: credential.id) as? DeferredCredential)
    #expect(stored.progressionState == state)
    #expect(stored.pollingInterval == credential.pollingInterval)
    #expect(stored.polledAt == now)
  }

  @Test
  func updateProgressionState_inProgress_clearsAStoredFailure() async throws {
    let credential = try await createAndRead(deferredCredential: .Mock.sample)
    try await repository.updateProgressionState(.walletError, deferredCredentialId: credential.id)

    try await repository.updateProgressionState(.inProgress, deferredCredentialId: credential.id)

    let stored = try #require(try await repository.get(id: credential.id) as? DeferredCredential)
    #expect(stored.progressionState == .inProgress)
  }

  @Test
  func updatePendingDeferred_pendingAnswerClearsAStoredFailure() async throws {
    let created = try await createAndRead(deferredCredential: .Mock.sample)
    try await repository.updateProgressionState(.issuanceFailed, deferredCredentialId: created.id)
    var polled = try await storedDeferredCredential(id: created.id)
    polled.progressionState = .inProgress

    try await repository.updatePendingDeferred(polled)

    let updated = try await storedDeferredCredential(id: created.id)
    #expect(updated.progressionState == .inProgress)
  }

  @Test
  func updateProgressionState_verifiableCredential_throwsUnsupportedCredential() async throws {
    let credential = try await repository.create(
      verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())]))

    await #expect(throws: CredentialRepositoryError.unsupportedCredential) {
      try await repository.updateProgressionState(.invalid, deferredCredentialId: credential.id)
    }
  }

  @Test
  func markDeferredAsIssued_fillsTheDeferredCredentialInPlace() async throws {
    let keyBindings = makeHardwareKeyBindings(count: 2)
    let deferred = try await createAndRead(deferredCredential: makeDeferredCredential(keyBindings: keyBindings))
    let bundleItems = keyBindings.map { BundleItem(payload: Data("issued".utf8), keyBinding: $0) }

    let completed = try await repository.markDeferredAsIssued(
      id: deferred.id,
      with: makeVerifiableCredential(bundleItems: bundleItems, progressionState: .unaccepted))

    #expect(completed.id == deferred.id)
    let stored = try #require(try await repository.get(id: deferred.id) as? VerifiableCredential)
    #expect(stored.progressionState == .unaccepted)
    #expect(stored.bundleItems.map(\.payload) == bundleItems.map(\.payload))
    #expect(stored.bundleItems.compactMap(\.keyBinding?.id) == keyBindings.map(\.id))
    #expect(try await repository.getAllDeferredCredentials().isEmpty)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 0)
  }

  @Test(arguments: [true, false])
  func markDeferredAsIssued_thenAccept_recordsTheIssuanceOnlyWhenHistoryIsOn(recordsHistory: Bool) async throws {
    let keyBindings = makeHardwareKeyBindings(count: 1)
    let deferred = try await createAndRead(deferredCredential: makeDeferredCredential(keyBindings: keyBindings))
    _ = try await repository.markDeferredAsIssued(
      id: deferred.id,
      with: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data("issued".utf8), keyBinding: keyBindings[0])], progressionState: .unaccepted))

    _ = try await repository.accept(credentialId: deferred.id, recordsHistory: recordsHistory, complianceStatement: Data("statement".utf8))

    let database = Container.shared.dataStore()
    let entity = try #require(try database.get(CredentialEntity.self, forPrimaryKey: deferred.id))
    let issuances = try database.get(IssuanceEntity.self)
    #expect(issuances.map(\.batch?.id) == (recordsHistory ? [entity.batches.first?.id] : []))
    #expect(entity.batches.first?.media.contains { $0.type == .nonComplianceTrustListStatement } == recordsHistory)
  }

  @Test
  func markDeferredAsIssued_thenUpdateStatus_keepsTheHolderKeyBindings() async throws {
    let keyBindings = makeHardwareKeyBindings(count: 2)
    let deferred = try await createAndRead(deferredCredential: makeDeferredCredential(keyBindings: keyBindings))
    let bundleItems = keyBindings.map { BundleItem(payload: Data(), keyBinding: $0) }
    let completed = try await repository.markDeferredAsIssued(id: deferred.id, with: makeVerifiableCredential(bundleItems: bundleItems))

    let updated = try await repository.updateStatuses([completed.bundleItems[0].id: .valid], credentialId: completed.id)

    #expect(updated.bundleItems.compactMap(\.keyBinding?.id) == keyBindings.map(\.id))
  }

  @Test
  func markDeferredAsIssued_issuedItemsSharingThePendingKeyBinding_keepsEveryItem() async throws {
    let sharedKeyBinding = makeHardwareKeyBindings(count: 1)[0]
    let deferred = try await createAndRead(deferredCredential: makeDeferredCredential(keyBindings: [sharedKeyBinding]))
    let bundleItems = (0..<3).map { index in BundleItem(payload: Data("issued-\(index)".utf8), keyBinding: sharedKeyBinding) }

    _ = try await repository.markDeferredAsIssued(id: deferred.id, with: makeVerifiableCredential(bundleItems: bundleItems))

    let stored = try #require(try await repository.get(id: deferred.id) as? VerifiableCredential)
    #expect(stored.bundleItems.count == 3)
    #expect(Set(stored.bundleItems.map(\.payload)) == Set(bundleItems.map(\.payload)))
    #expect(stored.bundleItems.compactMap(\.keyBinding?.id) == Array(repeating: sharedKeyBinding.id, count: 3))
    #expect(try Container.shared.dataStore().get(KeyBindingEntity.self).count == 1)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 0)
  }

  @Test
  func markDeferredAsIssued_issuedItemsSharingOneOfTwoPendingKeyBindings_keepsEveryItem() async throws {
    let keyBindings = makeHardwareKeyBindings(count: 2)
    let deferred = try await createAndRead(deferredCredential: makeDeferredCredential(keyBindings: keyBindings))
    let bundleItems = [keyBindings[0], keyBindings[0], keyBindings[1]].enumerated().map { index, keyBinding in
      BundleItem(payload: Data("issued-\(index)".utf8), keyBinding: keyBinding)
    }

    _ = try await repository.markDeferredAsIssued(id: deferred.id, with: makeVerifiableCredential(bundleItems: bundleItems))

    let stored = try #require(try await repository.get(id: deferred.id) as? VerifiableCredential)
    #expect(stored.bundleItems.count == 3)
    #expect(Set(stored.bundleItems.map(\.payload)) == Set(bundleItems.map(\.payload)))
    #expect(stored.bundleItems.filter { $0.keyBinding?.id == keyBindings[0].id }.count == 2)
    #expect(stored.bundleItems.filter { $0.keyBinding?.id == keyBindings[1].id }.count == 1)
    #expect(try Container.shared.dataStore().get(KeyBindingEntity.self).count == 2)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 0)
  }

  @Test(arguments: [VerifiableCredential.ProgressState.accepted, .unaccepted])
  func markDeferredAsIssued_followsTheAcceptanceOfEarlierBatches(earlierState: VerifiableCredential.ProgressState) async throws {
    let keyBindings = makeHardwareKeyBindings(count: 1)
    let earlier = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: [BundleItem(payload: Data("earlier".utf8))],
      progressionState: earlierState))
    let database = Container.shared.dataStore()
    let entity = try #require(try database.get(CredentialEntity.self, forPrimaryKey: earlier.id))
    let pendingBatch = try BatchEntity(makeDeferredCredential(keyBindings: keyBindings))
    try database.write { realm in
      entity.batches.append(pendingBatch.saved(in: realm))
    }

    _ = try await repository.markDeferredAsIssued(
      id: earlier.id,
      with: makeVerifiableCredential(
        bundleItems: [BundleItem(payload: Data("issued".utf8), keyBinding: keyBindings[0])],
        progressionState: .unaccepted))

    let storedBatch = try #require(try database.get(BatchEntity.self, forPrimaryKey: pendingBatch.id))
    #expect(storedBatch.state == (earlierState == .accepted ? .accepted : .notYetAccepted))
  }

  @Test
  func markDeferredAsIssued_issuedCredentialWithoutMedia_keepsTheDeferredMedia() async throws {
    let keyBindings = makeHardwareKeyBindings(count: 1)
    var deferred = makeDeferredCredential(keyBindings: keyBindings)
    deferred.media = [CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data("deferred bundle".utf8))]
    let created = try await createAndRead(deferredCredential: deferred)

    let issued = try await repository.markDeferredAsIssued(
      id: created.id,
      with: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data("issued".utf8), keyBinding: keyBindings[0])]))

    #expect(issued.media.map(\.kind) == [.ocaBundle])
  }

  @Test
  func markDeferredAsIssued_detachesTheEIDRequestCase() async throws {
    let keyBindings = makeHardwareKeyBindings(count: 1)
    let deferred = try await createAndRead(deferredCredential: makeDeferredCredential(keyBindings: keyBindings))
    let database = Container.shared.dataStore()
    let entity = try #require(try database.get(CredentialEntity.self, forPrimaryKey: deferred.id))
    let requestCase = EIDRequestCaseEntity()
    requestCase.id = "case-id"
    requestCase.credential = entity
    try database.save(requestCase)

    _ = try await repository.markDeferredAsIssued(
      id: deferred.id,
      with: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data(), keyBinding: keyBindings[0])]))

    let storedCase = try #require(try database.get(EIDRequestCaseEntity.self, forPrimaryKey: "case-id"))
    #expect(storedCase.credential == nil)
  }
}
