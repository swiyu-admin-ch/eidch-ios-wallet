import BITNetworking
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITActivity
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITEntities
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore

// MARK: - SubmitPresentationPersistenceTests

@MainActor
@Suite(.container, .serialized)
struct SubmitPresentationPersistenceTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())

    let credential = CompatibleCredential.Mock.BIT.credential
    let presentedItem = try #require(credential.presentableBundleItem)
    _ = try CredentialEntity.Mock.create(batches: [BatchEntity.Mock.create(items: [
      BatchItemEntity.Mock.create(id: presentedItem.id, statusListState: .valid),
    ])])
    presentedItemId = presentedItem.id

    let repository = OpenID4VPRepositoryProtocolSpy()
    let authorizationResponseBodyGenerator = AuthorizationResponseBodyGeneratorProtocolSpy()
    let authorizationResponseEncryptionGenerator = AuthorizationResponseEncryptionGeneratorProtocolSpy()
    let activityRepository = ActivityRepositoryProtocolSpy()
    authorizationResponseBodyGenerator.callAsFunctionForAuthorizationRequestWithOriginReturnValue = AuthorizationResponse(vpToken: ["id": ["token"]])
    authorizationResponseEncryptionGenerator.callAsFunctionForReturnValue = AuthorizationResponseEncryption(jwk: .Mock.validSample, algorithm: .A256GCM)
    repository.submitAuthorizationResponseToEncryptionReturnValue = nil
    activityRepository.isActivityHistoryEnabledReturnValue = true

    Container.shared.openID4VPRepository.register { repository }
    Container.shared.authorizationResponseBodyGenerator.register { authorizationResponseBodyGenerator }
    Container.shared.authorizationResponseEncryptionGenerator.register { authorizationResponseEncryptionGenerator }
    Container.shared.activityRepository.register { activityRepository }

    self.repository = repository
    self.activityRepository = activityRepository
    context = AuthorizationRequestContext(
      authorizationRequestJWS: .Mock.sample,
      compatibleCredentials: [CompatibleCredential(credential: credential, presentingPaths: [], dcqlQueryId: "pid")])
    useCase = SubmitPresentationUseCase()
  }

  // MARK: Internal

  @Test
  func success_countsTheItemAndKeepsThePresentation() async throws {
    try await useCase.execute(context: context).collect()

    #expect(try storedItem().presentationCount == 1)
    let presentation = try #require(try database.get(PresentationEntity.self).first)
    #expect(presentation.state == .accepted)
    #expect(presentation.verifierDid == context.authorizationRequest.clientIdentifier.clientId)
    #expect(presentation.batchItems.map(\.batchItem?.id) == [presentedItemId])
    #expect(presentation.batchItems.map(\.statusListState) == [.valid])
    #expect(presentation.media.map(\.data) == [Data(context.authorizationRequestJWS.rawJWS.utf8)])
  }

  @Test
  func connectionError_removesThePresentationAndKeepsTheCount() async throws {
    repository.submitAuthorizationResponseToEncryptionThrowableError = NetworkError(status: .noConnection)

    await #expect(throws: NetworkError.self) {
      try await useCase.execute(context: context).collect()
    }

    #expect(try storedItem().presentationCount == 1)
    #expect(try database.get(PresentationEntity.self).isEmpty)
    #expect(try database.get(MediaEntity.self).isEmpty)
  }

  @Test
  func verifierError_keepsThePresentation() async throws {
    repository.submitAuthorizationResponseToEncryptionThrowableError = NetworkError(status: .badRequest)

    await #expect(throws: NetworkError.self) {
      try await useCase.execute(context: context).collect()
    }

    #expect(try storedItem().presentationCount == 1)
    #expect(try database.get(PresentationEntity.self).count == 1)
  }

  @Test
  func historyDisabled_countsTheItemWithoutAPresentation() async throws {
    activityRepository.isActivityHistoryEnabledReturnValue = false

    try await useCase.execute(context: context).collect()

    #expect(try storedItem().presentationCount == 1)
    #expect(try database.get(PresentationEntity.self).isEmpty)
    #expect(try database.get(MediaEntity.self).isEmpty)
  }

  // MARK: Private

  private let realm: Realm
  private let presentedItemId: UUID
  private let repository: OpenID4VPRepositoryProtocolSpy
  private let activityRepository: ActivityRepositoryProtocolSpy
  private let context: AuthorizationRequestContext
  private let useCase: SubmitPresentationUseCase

  private var database: RealmDataStoreProtocol {
    realm.refresh()
    return Container.shared.dataStore()
  }

  private func storedItem() throws -> BatchItemEntity {
    try #require(try database.get(BatchItemEntity.self, forPrimaryKey: presentedItemId))
  }
}
