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
@testable import BITOpenID
@testable import BITSdJWT
@testable import BITTestingCore
@testable import BITVault

// MARK: - CredentialRepositoryTest + Writes

extension CredentialRepositoryTest {

  // MARK: Internal

  @Test
  func createAndGet_returnsTheSameCredential() async throws {
    let credential = try await repository.create(verifiableCredential: .Mock.sample)

    let savedCredential = try await repository.get(id: credential.id)

    #expect(credential == savedCredential as? VerifiableCredential)
  }

  @Test
  func create_storesNoRenderingOrDisplayImages() async throws {
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential())

    let database = Container.shared.dataStore()
    #expect(try database.get(CredentialEntity.self, forPrimaryKey: credential.id)?.credentialRendering == nil)
    #expect(try database.get(CredentialRenderingEntity.self).isEmpty)
    #expect(try database.get(ImageEntity.self).isEmpty)
  }

  @Test
  func createAndUpdateStatus_returnTheStoredCredentialWithItsMedia() async throws {
    let credential = try makeMetadataRenderedCredential()
    let created = try await repository.create(verifiableCredential: credential)

    let updated = try await repository.updateStatuses([created.bundleItems[0].id: .revoked], credentialId: created.id)

    #expect(created.displays.isEmpty && created.issuerDisplays.isEmpty)
    #expect(updated.displays.isEmpty && updated.issuerDisplays.isEmpty)
    #expect(created.media == credential.media && updated.media == credential.media)
    #expect(updated.bundleItems.map(\.status) == [.revoked])
  }

  @Test
  func applyRefresh_notYetValidBatch_keepsThePreviousBatchActive() async throws {
    let previousItem = BundleItem(payload: Data("previous".utf8), status: .valid)
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: [previousItem],
      createdAt: Date(timeIntervalSince1970: 1_000)))
    var refreshedCredential = makeVerifiableCredential(
      id: credential.id,
      bundleItems: [BundleItem(payload: Data("refreshed".utf8))],
      createdAt: credential.createdAt,
      refreshedAt: Date())
    refreshedCredential.validFrom = Date().addingTimeInterval(86400)

    let stored = try await repository.applyRefresh(refreshedCredential)

    #expect(stored.bundleItems.map(\.id) == [previousItem.id])
    #expect(stored.status == .valid)
  }

  @Test
  func applyRefresh_itemsSharingANewKeyBinding_storeOneKeyBinding() async throws {
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: [BundleItem(payload: Data("previous".utf8))],
      createdAt: Date(timeIntervalSince1970: 1_000)))
    let sharedKeyBinding = makeHardwareKeyBindings(count: 1)[0]
    let refreshedCredential = makeVerifiableCredential(
      id: credential.id,
      bundleItems: (0..<2).map { _ in BundleItem(payload: Data("refreshed".utf8), keyBinding: sharedKeyBinding) },
      createdAt: credential.createdAt,
      refreshedAt: Date(timeIntervalSince1970: 2_000))

    let stored = try await repository.applyRefresh(refreshedCredential)

    #expect(stored.bundleItems.compactMap(\.keyBinding?.id) == [sharedKeyBinding.id, sharedKeyBinding.id])
    #expect(try Container.shared.dataStore().get(KeyBindingEntity.self).count == 1)
  }

  @Test
  func applyRefresh_credentialWithoutMedia_carriesTheStoredMediaOver() async throws {
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())], createdAt: Date(timeIntervalSince1970: 1_000))
    credential.media = [CredentialMedia(kind: .identityTrustStatement, mimeType: MimeType.jwt.rawValue, data: Data("trust statement".utf8))]
    let created = try await repository.create(verifiableCredential: credential)
    let refreshedCredential = makeVerifiableCredential(
      id: created.id,
      bundleItems: [BundleItem(payload: Data("refreshed".utf8))],
      createdAt: created.createdAt,
      refreshedAt: Date(timeIntervalSince1970: 2_000))

    _ = try await repository.applyRefresh(refreshedCredential)

    let entity = try #require(try Container.shared.dataStore().get(CredentialEntity.self, forPrimaryKey: created.id))
    #expect(entity.batches.map { $0.media.map(\.type) } == [[.identityTrustStatement], [.identityTrustStatement]])
  }

  @Test
  func createVerifiableCredential_unsupportedKeyAlgorithm_throwsAndStoresNothing() async throws {
    let keyBinding = KeyBinding(
      id: UUID(),
      algorithm: VaultAlgorithm.eciesEncryptionStandardVariableIVX963SHA512AESGCM.rawValue,
      bindingType: .hardware)

    await #expect(throws: (any Error).self) {
      _ = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItem: BundleItem(payload: Data(), keyBinding: keyBinding)))
    }
    #expect(try Container.shared.dataStore().get(CredentialEntity.self).isEmpty)
  }

  @Test
  func applyRefresh_returnsTheMediaOfTheNewBatch() async throws {
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())], createdAt: Date(timeIntervalSince1970: 1_000))
    credential.selectedConfigurationId = CredentialIssuerMetadata.Mock.sampleConfigurationId
    credential.media = try [Self.jsonMetadataMedia(CredentialIssuerMetadata.Mock.sampleData)]
    let created = try await repository.create(verifiableCredential: credential)
    var refreshedCredential = makeVerifiableCredential(
      id: created.id,
      bundleItems: [BundleItem(payload: Data("refreshed".utf8))],
      createdAt: created.createdAt,
      refreshedAt: Date(timeIntervalSince1970: 2_000))
    refreshedCredential.selectedConfigurationId = CredentialIssuerMetadata.Mock.sampleConfigurationId
    refreshedCredential.media = try [Self.jsonMetadataMedia(CredentialIssuerMetadata.Mock.sampleData(renamingCredentialTo: "refreshed"))]

    let refreshed = try await repository.applyRefresh(refreshedCredential)
    let read = try #require(try await repository.get(id: created.id) as? VerifiableCredential)
    let renderer = Container.shared.credentialRenderer()

    #expect(await renderer.render(created).displays.map(\.name) == CredentialIssuerMetadata.Mock.sampleCredentialNames)
    #expect(await renderer.render(refreshed).displays.map(\.name) == ["refreshed", "refreshed"])
    #expect(await renderer.render(read).displays.map(\.name) == ["refreshed", "refreshed"])
    #expect(read.media == refreshedCredential.media)
  }

  @Test
  func createVerifiableCredential_storesTheIssuanceMediaOncePerContent() async throws {
    let ocaBundle = CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data("shared oca".utf8))
    let metadata = CredentialMedia(kind: .issuerMetadata, mimeType: MimeType.json.rawValue, data: Data(#"{"credential_issuer":"https://issuer"}"#.utf8))
    var first = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())])
    first.media = [metadata, ocaBundle]
    var second = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())])
    second.media = [ocaBundle]

    let created = try await repository.create(verifiableCredential: first)
    _ = try await repository.create(verifiableCredential: second)

    let media = try Container.shared.dataStore().get(MediaEntity.self)
    #expect(media.count == 2)
    let read = try #require(try await repository.get(id: created.id) as? VerifiableCredential)
    #expect(Set(read.media) == [metadata, ocaBundle])
  }

  @Test
  func createVerifiableCredential_mediaOverTheSizeLimit_throwsAndStoresNothing() async throws {
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())])
    let byteCount = RealmLimits.maximumBinarySize + 1
    credential.media = [CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data(count: byteCount))]

    await #expect(throws: MediaEntityError.dataTooLarge(byteCount: byteCount)) {
      _ = try await repository.create(verifiableCredential: credential)
    }
    #expect(try Container.shared.dataStore().get(CredentialEntity.self).isEmpty)
    #expect(try Container.shared.dataStore().get(MediaEntity.self).isEmpty)
  }

  @Test
  func createVerifiableCredential_storedKeyBindingAndMedia_areUpdatedNotDuplicated() async throws {
    let keyBinding = makeHardwareKeyBindings(count: 1)[0]
    let ocaBundle = CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data("shared oca".utf8))
    let database = Container.shared.dataStore()
    try database.write { realm in
      let storedKeyBinding = try KeyBindingEntity(keyBinding)
      storedKeyBinding.keychainAlias = "stored-alias"
      let storedMedia = MediaEntity(data: ocaBundle.data, type: .ocaBundle, mimeType: nil)
      realm.add(storedKeyBinding)
      realm.add(storedMedia)
    }
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data(), keyBinding: keyBinding)])
    credential.media = [ocaBundle]

    let created = try await repository.create(verifiableCredential: credential)

    #expect(try database.get(KeyBindingEntity.self).map(\.keychainAlias) == [keyBinding.id.uuidString])
    #expect(try database.get(MediaEntity.self).map(\.mimeType) == [ocaBundle.mimeType])
    let entity = try #require(try database.get(CredentialEntity.self, forPrimaryKey: created.id))
    #expect(entity.displayBatch()?.items.first?.keyBinding?.id == keyBinding.id)
  }

  @Test
  func applyRefresh_preservesExistingActivities() async throws {
    let credential = VerifiableCredential.Mock.sample
    let activityId = UUID()
    let activity = try CredentialActivityEntity.Mock.create(id: activityId, createParent: false)
    _ = try CredentialEntity.Mock.create(id: credential.id, activities: [activity])
    _ = try await repository.applyRefresh(credential)

    let database = Container.shared.dataStore()
    let updatedEntity = try #require(try database.get(CredentialEntity.self, forPrimaryKey: credential.id))
    #expect(updatedEntity.activities.count == 1)
    #expect(updatedEntity.activities.first?.id == activityId)
  }

  @Test
  func accept_storesTheAcceptedState() async throws {
    let bundleItems = [BundleItem(payload: Data())]
    let credential = try await repository.create(
      verifiableCredential: makeVerifiableCredential(bundleItems: bundleItems, progressionState: .unaccepted))

    let accepted = try await repository.accept(credentialId: credential.id, recordsHistory: true, complianceStatement: nil)

    #expect(accepted.progressionState == .accepted)
    let stored = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    #expect(stored.progressionState == .accepted)
  }

  @Test
  func accept_recordsOneIssuanceForTheAcceptedBatch() async throws {
    let credential = try await repository.create(
      verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())], progressionState: .unaccepted))

    _ = try await repository.accept(credentialId: credential.id, recordsHistory: true, complianceStatement: nil)
    _ = try await repository.accept(credentialId: credential.id, recordsHistory: true, complianceStatement: nil)

    let database = Container.shared.dataStore()
    let entity = try #require(try database.get(CredentialEntity.self, forPrimaryKey: credential.id))
    let issuances = try database.get(IssuanceEntity.self)
    #expect(issuances.count == 1)
    #expect(issuances.first?.batch?.id == entity.batches.first?.id)
    #expect(entity.batches.first?.media.contains { $0.type == .nonComplianceTrustListStatement } == false)
  }

  @Test
  func accept_savesTheBestStatusListStateOfTheBatchOnTheIssuance() async throws {
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(
      bundleItems: [BundleItem(payload: Data("revoked".utf8), status: .revoked), BundleItem(payload: Data("valid".utf8), status: .valid)],
      progressionState: .unaccepted))

    _ = try await repository.accept(credentialId: credential.id, recordsHistory: true, complianceStatement: nil)

    let issuance = try #require(try Container.shared.dataStore().get(IssuanceEntity.self).first)
    #expect(issuance.statusListState == .valid)
  }

  @Test
  func accept_historyDisabled_acceptsWithoutRecordingTheIssuanceOrTheStatement() async throws {
    let credential = try await repository.create(
      verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())], progressionState: .unaccepted))

    let accepted = try await repository.accept(credentialId: credential.id, recordsHistory: false, complianceStatement: Self.complianceStatement)

    #expect(accepted.progressionState == .accepted)
    let database = Container.shared.dataStore()
    #expect(try database.get(IssuanceEntity.self).isEmpty)
    #expect(try database.get(MediaEntity.self).filter { $0.type == .nonComplianceTrustListStatement }.isEmpty)
  }

  @Test
  func accept_historyEnabledLater_doesNotRecordTheEarlierAcceptance() async throws {
    let credential = try await repository.create(
      verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())], progressionState: .unaccepted))

    _ = try await repository.accept(credentialId: credential.id, recordsHistory: false, complianceStatement: nil)
    _ = try await repository.accept(credentialId: credential.id, recordsHistory: true, complianceStatement: nil)

    #expect(try Container.shared.dataStore().get(IssuanceEntity.self).isEmpty)
  }

  @Test
  func accept_withComplianceStatement_storesItOnTheAcceptedBatch() async throws {
    let credential = try await repository.create(
      verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())], progressionState: .unaccepted))

    let accepted = try await repository.accept(credentialId: credential.id, recordsHistory: true, complianceStatement: Self.complianceStatement)

    let database = Container.shared.dataStore()
    let issuance = try #require(try database.get(IssuanceEntity.self).first)
    let statements = issuance.batch?.media.filter { $0.type == .nonComplianceTrustListStatement } ?? []
    #expect(statements.map(\.data) == [Self.complianceStatement])
    #expect(statements.first?.mimeType == MimeType.jwt.rawValue)
    #expect(accepted.media == credential.media)
  }

  @Test
  func accept_sameComplianceStatementForTwoCredentials_storesItOnce() async throws {
    for _ in 0..<2 {
      let credential = try await repository.create(
        verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())], progressionState: .unaccepted))
      _ = try await repository.accept(credentialId: credential.id, recordsHistory: true, complianceStatement: Self.complianceStatement)
    }

    let database = Container.shared.dataStore()
    #expect(try database.get(IssuanceEntity.self).count == 2)
    #expect(try database.get(MediaEntity.self).filter { $0.type == .nonComplianceTrustListStatement }.count == 1)
  }

  @Test
  func accept_statementTooLarge_acceptsWithoutTheStatement() async throws {
    let credential = try await repository.create(
      verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())], progressionState: .unaccepted))
    let statement = Data(count: RealmLimits.maximumBinarySize + 1)

    let accepted = try await repository.accept(credentialId: credential.id, recordsHistory: true, complianceStatement: statement)

    #expect(accepted.progressionState == .accepted)
    let database = Container.shared.dataStore()
    #expect(try database.get(IssuanceEntity.self).count == 1)
    #expect(try database.get(MediaEntity.self).filter { $0.type == .nonComplianceTrustListStatement }.isEmpty)
  }

  @Test
  func accept_deferredCredential_throwsUnsupportedCredential() async throws {
    let deferred = try await createAndRead(deferredCredential: makeDeferredCredential(keyBindings: []))
    await #expect(throws: CredentialRepositoryError.unsupportedCredential) {
      _ = try await repository.accept(credentialId: deferred.id, recordsHistory: true, complianceStatement: nil)
    }
  }

  @Test
  func updateStatuses_changesOnlyThoseBundleItems() async throws {
    let bundleItems = [BundleItem(payload: Data(), status: .valid), BundleItem(payload: Data(), status: .valid)]
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: bundleItems))

    let updated = try await repository.updateStatuses([bundleItems[1].id: .revoked], credentialId: credential.id)

    #expect(updated.bundleItems.map(\.status) == [.valid, .revoked])
    let stored = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    #expect(stored.bundleItems.map(\.status) == [.valid, .revoked])
  }

  @Test
  func updateStatuses_severalBundleItems_storesEveryChangeAndSkipsUnknown() async throws {
    let bundleItems = (0..<4).map { BundleItem(payload: Data("item-\($0)".utf8), status: .valid) }
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: bundleItems))

    let updated = try await repository.updateStatuses(
      [bundleItems[0].id: .revoked, bundleItems[1].id: .suspended, bundleItems[2].id: .unknown],
      credentialId: credential.id)

    #expect(updated.bundleItems.map(\.status) == [.revoked, .suspended, .valid, .valid])
    #expect(updated.presentableBundleItem?.id == bundleItems[2].id)
    let stored = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    #expect(stored.bundleItems.map(\.status) == [.revoked, .suspended, .valid, .valid])
  }

  @Test(arguments: [CredentialStatus.unknown, .unsupported, .expired, .businessExpired, .notYetValid])
  func updateStatuses_resultWithoutStatusListState_keepsTheStoredState(status: CredentialStatus) async throws {
    let bundleItems = [BundleItem(payload: Data(), status: .suspended)]
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: bundleItems))

    let updated = try await repository.updateStatuses([bundleItems[0].id: status], credentialId: credential.id)

    #expect(updated.bundleItems.map(\.status) == [.suspended])
  }

  @Test
  func recordExpiry_earlierDate_reportsTheCredentialExpired() async throws {
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data(), status: .valid)])
    credential.validUntil = Date().addingTimeInterval(86400)
    let created = try await repository.create(verifiableCredential: credential)

    let updated = try await repository.recordExpiry(
      at: Date().addingTimeInterval(-60),
      bundleItemId: created.bundleItems[0].id,
      credentialId: created.id)

    #expect(updated.status == .expired)
  }

  @Test
  func recordExpiry_laterDate_keepsTheStoredDate() async throws {
    let validUntil = Date(timeIntervalSince1970: 4_000_000_000)
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data(), status: .valid)])
    credential.validUntil = validUntil
    let created = try await repository.create(verifiableCredential: credential)

    let updated = try await repository.recordExpiry(
      at: validUntil.addingTimeInterval(86400),
      bundleItemId: created.bundleItems[0].id,
      credentialId: created.id)

    #expect(updated.validUntil == validUntil)
  }

  @Test
  func recordExpiry_openEndedBatch_storesTheDate() async throws {
    let validUntil = Date(timeIntervalSince1970: 4_000_000_000)
    let created = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data(), status: .valid)]))

    let updated = try await repository.recordExpiry(
      at: validUntil,
      bundleItemId: created.bundleItems[0].id,
      credentialId: created.id)

    #expect(updated.validUntil == validUntil)
  }

  @Test
  func updateStatuses_unknownBundleItem_throwsBundleItemNotFound() async throws {
    let credential = try await repository.create(
      verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())]))

    await #expect(throws: CredentialRepositoryError.bundleItemNotFound) {
      _ = try await repository.updateStatuses([UUID(): .revoked], credentialId: credential.id)
    }
  }

  @Test
  func recordRefreshAttempt_storesTheDate() async throws {
    let credential = try await repository.create(
      verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())]))
    let date = Date(timeIntervalSince1970: 1_760_000_000)

    try await repository.recordRefreshAttempt(credentialId: credential.id, at: date)

    let stored = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    #expect(stored.lastRefreshAttemptAt == date)
  }

  @Test
  func presenting_setsPresentedAndAdvancesToTheNextUnpresentedItem() async throws {
    let bundleItems = [
      BundleItem(payload: Data("first".utf8)),
      BundleItem(payload: Data("second".utf8)),
      BundleItem(payload: Data("third".utf8), presented: true),
    ]
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: bundleItems))

    try await present(bundleItems[0].id)

    let stored = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    #expect(stored.bundleItems.map(\.presented) == [true, false, true])
    #expect(stored.nextPresentableBundleItemId == bundleItems[1].id)
  }

  @Test
  func presenting_nextItemIsTheLeastPresentedOne() async throws {
    let bundleItems = [
      BundleItem(payload: Data("first".utf8)),
      BundleItem(payload: Data("second".utf8)),
      BundleItem(payload: Data("third".utf8), presented: true),
    ]
    let credential = try await repository.create(
      verifiableCredential: makeVerifiableCredential(bundleItems: bundleItems, nextPresentableBundleItemId: bundleItems[1].id))

    try await present(bundleItems[1].id)

    let stored = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    #expect(stored.bundleItems[1].presented)
    #expect(stored.nextPresentableBundleItemId == bundleItems[0].id)
  }

  @Test
  func presenting_allItemsPresented_keepsAnExistingItem() async throws {
    let bundleItems = [
      BundleItem(payload: Data("first".utf8), presented: true),
      BundleItem(payload: Data("second".utf8), presented: true),
    ]
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: bundleItems))

    try await present(bundleItems[0].id)

    let stored = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    #expect(try bundleItems.map(\.id).contains(#require(stored.nextPresentableBundleItemId)))
  }

  @Test
  func presenting_keepsAStatusWrittenAfterTheCredentialWasRead() async throws {
    let bundleItems = [BundleItem(payload: Data("first".utf8), status: .valid), BundleItem(payload: Data("second".utf8))]
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: bundleItems))
    let snapshot = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    try await repository.updateStatuses([bundleItems[0].id: .revoked], credentialId: credential.id)

    try await present(#require(snapshot.nextPresentableBundleItemId))

    let stored = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    #expect(stored.bundleItems[0].status == .revoked)
    #expect(stored.bundleItems[0].presented)
  }

  // MARK: Private

  private static let complianceStatement = Data("compliance statement".utf8)

  private func present(_ bundleItemId: UUID) async throws {
    try await PresentationRepository().countPresentation(of: [bundleItemId])
  }
}
