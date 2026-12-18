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

// MARK: - CredentialRepositoryTest + Delete

extension CredentialRepositoryTest {

  // MARK: Internal

  @Test
  func delete_removesTheCredential() async throws {
    let credential = try await repository.create(verifiableCredential: .Mock.sample)

    try await repository.delete(credential.id)

    await expectCredentialNotFound(id: credential.id)
  }

  @Test(arguments: KeyPairOwner.allCases)
  func delete_deletesTheKeyPairOfTheCredential(owner: KeyPairOwner) async throws {
    let keyBinding = KeyBinding(
      id: UUID(),
      algorithm: VaultAlgorithm.eciesEncryptionStandardVariableIVX963SHA256AESGCM.rawValue,
      bindingType: .hardware)
    let credentialId = try await createCredential(holding: keyBinding, as: owner)

    try await repository.delete(credentialId)

    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 1)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmReceivedArguments?.identifier == keyBinding.id.uuidString)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmReceivedArguments?.algorithm == .eciesEncryptionStandardVariableIVX963SHA256AESGCM)
  }

  @Test(arguments: KeyDeletionFailure.allCases)
  func delete_keyDeletionFailure_stillDeletesTheCredential(failure: KeyDeletionFailure) async throws {
    let algorithm: String
    switch failure {
    case .unknownAlgorithm:
      algorithm = KeyBindingEntity.Algorithm.edDSA.rawValue
    case .keyManagerThrows:
      algorithm = VaultAlgorithm.eciesEncryptionStandardVariableIVX963SHA256AESGCM.rawValue
      keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmThrowableError = TestingError.error
    }
    let keyBinding = KeyBinding(id: UUID(), algorithm: algorithm, bindingType: .hardware)
    let bundleItem = BundleItem(payload: Data(), keyBinding: keyBinding)
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItem: bundleItem))
    #expect(try Container.shared.dataStore().get(KeyBindingEntity.self, forPrimaryKey: keyBinding.id) != nil)

    try await repository.delete(credential.id)

    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == failure.expectedDeleteKeyPairCallsCount)
    await expectCredentialNotFound(id: credential.id)
  }

  @Test
  func delete_deleteKeyPairsFalse_deleteKeyPairNotCalled() async throws {
    let deferredCredential = DeferredCredential(
      transactionId: "tx-id",
      format: formatMock,
      issuerUrl: issuerUrl,
      keyBindings: [],
      authentication: CredentialAuthentication(accessToken: "accessToken"))
    let createdDeferredCredential = try await createAndRead(deferredCredential: deferredCredential)

    try await repository.delete(createdDeferredCredential.id, deleteKeyPairs: false)

    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 0)
    await expectCredentialNotFound(id: createdDeferredCredential.id)
  }

  @Test
  func delete_deferredCredential_deletesItsKeyBindings() async throws {
    let keyBindings = makeHardwareKeyBindings(count: 1)
    let deferred = try await createAndRead(deferredCredential: makeDeferredCredential(keyBindings: keyBindings))

    try await repository.delete(deferred.id, deleteKeyPairs: false)

    let storedKeyBinding = try Container.shared.dataStore().get(KeyBindingEntity.self, forPrimaryKey: keyBindings[0].id)
    #expect(storedKeyBinding == nil)
  }

  @Test
  func delete_keyBindingSharedByItemsAndOfUnknownAlgorithm_deletesEachKnownKeyOnce() async throws {
    let keyBinding = makeHardwareKeyBindings(count: 1)[0]
    let unknownAlgorithmKeyBinding = KeyBinding(id: UUID(), algorithm: KeyBindingEntity.Algorithm.edDSA.rawValue, bindingType: .hardware)
    let created = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: [
      BundleItem(payload: Data(), keyBinding: keyBinding),
      BundleItem(payload: Data(), keyBinding: keyBinding),
      BundleItem(payload: Data(), keyBinding: unknownAlgorithmKeyBinding),
    ]))

    try await repository.delete(created.id)

    #expect(try Container.shared.dataStore().get(KeyBindingEntity.self).isEmpty)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 1)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmReceivedArguments?.identifier == keyBinding.id.uuidString)
  }

  @Test
  func delete_removesTheWholeGraph() async throws {
    let keyBindings = makeHardwareKeyBindings(count: 2)
    var credential = makeVerifiableCredential(
      bundleItems: keyBindings.map { BundleItem(payload: Data(), keyBinding: $0) },
      progressionState: .unaccepted)
    credential.media = [CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data("oca".utf8))]
    credential.authentication = CredentialAuthentication(accessToken: "access-token", tokenType: .dpop, dpopBinding: makeHardwareKeyBindings(count: 1)[0])
    let created = try await repository.create(verifiableCredential: credential)
    _ = try await repository.accept(credentialId: created.id, recordsHistory: true, complianceStatement: nil)

    try await repository.delete(created.id)

    let database = Container.shared.dataStore()
    #expect(try database.get(CredentialEntity.self).isEmpty)
    #expect(try database.get(BatchEntity.self).isEmpty)
    #expect(try database.get(BatchItemEntity.self).isEmpty)
    #expect(try database.get(KeyBindingEntity.self).isEmpty)
    #expect(try database.get(IssuanceEntity.self).isEmpty)
    #expect(try database.get(MediaEntity.self).isEmpty)
    #expect(keyManagerSpy.deleteKeyPairWithIdentifierAlgorithmCallsCount == 3)
  }

  @Test
  func delete_removesTheActivitiesWithTheCredential() async throws {
    let activity = try CredentialActivityEntity.Mock.create(createParent: false)
    let credential = try CredentialEntity.Mock.create(activities: [activity])

    try await repository.delete(credential.id)

    let database = Container.shared.dataStore()
    #expect(try database.get(CredentialEntity.self).isEmpty)
    #expect(try database.get(CredentialActivityEntity.self).isEmpty)
  }

  @Test
  func delete_removesThePresentationsOfItsItemsAndTheirRequestObjects() async throws {
    let credential = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())]))
    let presentationRepository = PresentationRepository()
    try await presentationRepository.recordAcceptance(presentation(of: credential.bundleItems))
    try await presentationRepository.recordDecline(presentation(of: credential.bundleItems))

    try await repository.delete(credential.id)

    let database = Container.shared.dataStore()
    #expect(try database.get(PresentationEntity.self).isEmpty)
    #expect(try database.get(MediaEntity.self).isEmpty)
  }

  @Test
  func delete_presentationSharedWithAnotherCredential_keepsItForTheOtherItem() async throws {
    let deleted = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())]))
    let kept = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())]))
    let shared = presentation(of: deleted.bundleItems + kept.bundleItems)
    let presentationRepository = PresentationRepository()
    try await presentationRepository.countPresentation(of: shared.batchItemIds)
    try await presentationRepository.recordAcceptance(shared)

    try await repository.delete(deleted.id)

    let database = Container.shared.dataStore()
    let presentation = try #require(try database.get(PresentationEntity.self, forPrimaryKey: shared.id))
    #expect(presentation.batchItems.map(\.batchItem?.id) == kept.bundleItems.map(\.id))
    #expect(presentation.media.count == 1)
    #expect(try database.get(BatchItemEntity.self, forPrimaryKey: kept.bundleItems[0].id)?.presentationCount == 1)
  }

  @Test
  func delete_keepsThePresentationsOfOtherCredentials() async throws {
    let deleted = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())]))
    let kept = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())]))
    let presentationRepository = PresentationRepository()
    try await presentationRepository.recordAcceptance(presentation(of: deleted.bundleItems))
    let keptPresentation = presentation(of: kept.bundleItems)
    try await presentationRepository.recordAcceptance(keptPresentation)

    try await repository.delete(deleted.id)

    let database = Container.shared.dataStore()
    #expect(try database.get(PresentationEntity.self).map(\.id) == [keptPresentation.id])
    #expect(try database.get(MediaEntity.self).count == 1)
  }

  // MARK: Private

  private func presentation(of bundleItems: [BundleItem]) -> PresentationRecord {
    PresentationRecord(verifierDid: "did:example:verifier", batchItemIds: bundleItems.map(\.id), requestObject: Data("request object".utf8))
  }
}
