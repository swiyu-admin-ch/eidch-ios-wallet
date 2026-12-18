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

// MARK: - CredentialRepositoryTest + Reads

extension CredentialRepositoryTest {

  // MARK: Internal

  @Test
  func count_success() async throws {
    _ = try await repository.create(verifiableCredential: .Mock.sample)
    try await repository.create(deferredCredential: .Mock.sample)

    let count = try repository.count()

    #expect(count == 1)
  }

  @Test
  func getAll_returnsEveryCredentialSortedByDisplayOrder() async throws {
    let readyForActivation = try await repository.create(
      verifiableCredential: makeVerifiableCredential(progressionState: .unaccepted))
    let active = try await repository.create(
      verifiableCredential: makeVerifiableCredential(progressionState: .accepted, status: .valid))
    let ghost = try await repository.create(
      verifiableCredential: makeVerifiableCredential(progressionState: .accepted, status: .unknown))
    let rejected = try await repository.create(
      verifiableCredential: makeVerifiableCredential(progressionState: .accepted, status: .suspended))
    let inProgress = try await createAndRead(deferredCredential: .Mock.sample)

    let credentials = try await repository.getAll()

    #expect(credentials.map(\.id) == [readyForActivation.id, active.id, inProgress.id, ghost.id, rejected.id])
  }

  @Test
  func getIssuanceSummary_success() async throws {
    let firstBundleItem = BundleItem(payload: Data("first".utf8), presented: false)
    let secondBundleItem = BundleItem(payload: Data("second".utf8), presented: true)
    let thirdBundleItem = BundleItem(payload: Data("third".utf8), presented: false)
    let issuedAt = Date(timeIntervalSince1970: 1_234_567)
    let credential = VerifiableCredential(
      createdAt: issuedAt,
      progressionState: .accepted,
      bundleItems: [firstBundleItem, secondBundleItem, thirdBundleItem],
      nextPresentableBundleItemId: firstBundleItem.id,
      format: formatMock,
      issuerUrl: issuerUrl,
      issuer: "issuer",
      authentication: CredentialAuthentication(accessToken: "accessToken"))
    let createdCredential = try await repository.create(verifiableCredential: credential)

    let summary = try await repository.getIssuanceSummary(id: createdCredential.id)

    #expect(summary == CredentialIssuanceSummary(issuedAt: issuedAt, refreshedAt: nil, available: 2, total: 3))
  }

  @Test
  func getIssuanceSummary_refreshedCredential_reportsBothDates() async throws {
    let issuedAt = Date(timeIntervalSince1970: 1_234_567)
    let refreshedAt = Date(timeIntervalSince1970: 2_345_678)
    let bundleItem = BundleItem(payload: Data("first".utf8), presented: false)
    let credential = VerifiableCredential(
      createdAt: issuedAt,
      refreshedAt: refreshedAt,
      progressionState: .accepted,
      bundleItems: [bundleItem],
      nextPresentableBundleItemId: bundleItem.id,
      format: formatMock,
      issuerUrl: issuerUrl,
      issuer: "issuer",
      authentication: CredentialAuthentication(accessToken: "accessToken"))
    let createdCredential = try await repository.create(verifiableCredential: credential)

    let summary = try await repository.getIssuanceSummary(id: createdCredential.id)

    #expect(summary.issuedAt == issuedAt)
    #expect(summary.refreshedAt == refreshedAt)
  }

  @Test
  func getIssuanceSummary_deferredCredential_throwsUnsupportedCredential() async throws {
    let credential = try await createAndRead(deferredCredential: .Mock.sample)

    await #expect(throws: CredentialRepositoryError.unsupportedCredential) {
      _ = try await repository.getIssuanceSummary(id: credential.id)
    }
  }

  @Test
  func getAllVerifiableCredentials() async throws {
    _ = try await repository.create(verifiableCredential: .Mock.sample)
    _ = try await repository.create(verifiableCredential: .Mock.diploma)
    try await repository.create(deferredCredential: .Mock.sample)

    let credentials = try await repository.getAllVerifiableCredentials()

    #expect(credentials.map(\.id) == [VerifiableCredential.Mock.sample.id, VerifiableCredential.Mock.diploma.id])
  }

  @Test
  func get_verifiableCredential_returnsTheStoredCredentialWithItsMedia() async throws {
    let credential = try makeMetadataRenderedCredential()
    let created = try await repository.create(verifiableCredential: credential)

    let read = try #require(try await repository.get(id: created.id) as? VerifiableCredential)

    #expect(read.id == created.id)
    #expect(read.displays.isEmpty && read.issuerDisplays.isEmpty && read.clusters.isEmpty)
    #expect(read.media == credential.media)
  }

  @Test
  func get_deferredCredential_returnsThePendingBatchMedia() async throws {
    let credential = try makeMetadataDeferredCredential()
    let created = try await createAndRead(deferredCredential: credential)

    let read = try #require(try await repository.get(id: created.id) as? DeferredCredential)

    #expect(read.id == created.id)
    #expect(read.displays.isEmpty)
    #expect(read.media == credential.media)
  }

  @Test
  func get_unknownCredential_throwsNotFound() async {
    await #expect(throws: CredentialRepositoryError.notFound) {
      _ = try await repository.get(id: UUID())
    }
  }

  @Test
  func listings_returnTheStoredCredentialsWithTheirMedia() async throws {
    let verifiableCredential = try makeMetadataRenderedCredential()
    let deferredCredential = try makeMetadataDeferredCredential()
    _ = try await repository.create(verifiableCredential: verifiableCredential)
    try await repository.create(deferredCredential: deferredCredential)

    let all = try await repository.getAll()
    let verifiable = try await repository.getAllVerifiableCredentials()
    let accepted = try await repository.getAllAcceptedVerifiableCredentials()
    let deferred = try await repository.getAllDeferredCredentials()

    #expect(all.count == 2 && all.allSatisfy { $0.displays.isEmpty && $0.issuerDisplays.isEmpty })
    #expect(verifiable.map(\.media) == [verifiableCredential.media])
    #expect(accepted.map(\.media) == [verifiableCredential.media])
    #expect(deferred.map(\.media) == [deferredCredential.media])
  }

  @Test
  func getAll_migratedJsonMetadata_carriesTheMediaTheCardIsRenderedFrom() async throws {
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())])
    credential.selectedConfigurationId = CredentialIssuerMetadata.Mock.sampleConfigurationId
    credential.media = try [Self.jsonMetadataMedia(CredentialIssuerMetadata.Mock.sampleData)]
    _ = try await repository.create(verifiableCredential: credential)

    let read = try #require(try await repository.getAll().first as? VerifiableCredential)
    let rendered = await Container.shared.credentialRenderer().render(read)

    #expect(rendered.displays.map(\.name) == CredentialIssuerMetadata.Mock.sampleCredentialNames)
    #expect(rendered.issuerDisplays.map(\.name) == CredentialIssuerMetadata.Mock.sampleStatementEntityNames)
  }

  @Test
  func get_returnsEveryMediaOfTheActiveBatch() async throws {
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())])
    credential.media = [
      CredentialMedia(kind: .issuerMetadata, mimeType: MimeType.jwt.rawValue, data: Data("metadata".utf8)),
      CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data("oca".utf8)),
      CredentialMedia(kind: .credentialJson, mimeType: MimeType.json.rawValue, data: Data("{}".utf8)),
    ]
    let created = try await repository.create(verifiableCredential: credential)

    let read = try #require(try await repository.get(id: created.id) as? VerifiableCredential)

    #expect(read.media == credential.media)
  }

  @Test
  func get_afterRefresh_returnsTheMediaOfTheActiveBatch() async throws {
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data())], createdAt: Date(timeIntervalSince1970: 1_000))
    credential.media = [CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data("previous".utf8))]
    let created = try await repository.create(verifiableCredential: credential)
    var refreshedCredential = makeVerifiableCredential(
      id: created.id,
      bundleItems: [BundleItem(payload: Data("refreshed".utf8))],
      createdAt: created.createdAt,
      refreshedAt: Date(timeIntervalSince1970: 2_000))
    let refreshedBundle = CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data("refreshed".utf8))
    refreshedCredential.media = [refreshedBundle]
    _ = try await repository.applyRefresh(refreshedCredential)

    let read = try #require(try await repository.get(id: created.id) as? VerifiableCredential)

    #expect(read.media == [refreshedBundle])
  }

  @Test
  func createVerifiableCredential_severalItems_reportsBatchData() async throws {
    let bundleItems = (0..<3).map { _ in BundleItem(payload: Data()) }

    let createdCredential = try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItems: bundleItems))

    #expect(createdCredential.batchData == BatchData(batchSize: 3))
  }

  @Test
  func createVerifiableCredential_singleItem_reportsNoBatchData() async throws {
    var credential = VerifiableCredential.Mock.sample
    credential.batchData = BatchData(batchSize: 3)

    let createdCredential = try await repository.create(verifiableCredential: credential)

    #expect(createdCredential.batchData == nil)
  }

  @Test
  func getAllAcceptedVerifiableCredentials_returnsAcceptedSortedByDisplayOrder() async throws {
    let active = try await repository.create(
      verifiableCredential: makeVerifiableCredential(progressionState: .accepted, status: .valid))
    let rejected = try await repository.create(
      verifiableCredential: makeVerifiableCredential(progressionState: .accepted, status: .suspended))
    let ghost = try await repository.create(
      verifiableCredential: makeVerifiableCredential(progressionState: .accepted, status: .unknown))
    _ = try await repository.create(
      verifiableCredential: makeVerifiableCredential(progressionState: .unaccepted))
    try await repository.create(deferredCredential: .Mock.sample)

    let credentials = try await repository.getAllAcceptedVerifiableCredentials()

    #expect(credentials.map(\.id) == [active.id, ghost.id, rejected.id])
    #expect(credentials.allSatisfy { $0.progressionState == .accepted })
  }

  @Test
  func get_expiredBatch_reportsExpired() async throws {
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data(), status: .valid)])
    credential.validUntil = Date().addingTimeInterval(-60)

    let created = try await repository.create(verifiableCredential: credential)

    #expect(created.status == .expired)
  }

  @Test
  func get_pastExpiryDateClaim_reportsBusinessExpiredAndKeepsValidUntil() async throws {
    let payload = Data(VcSdJWS.Mock.sampleBusinessExpired.rawSdJWS.utf8)
    let didResolverHelper = DidResolverHelperProtocolSpy()
    didResolverHelper.getDidFromReturnValue = "did:tdw:example"
    Container.shared.didResolverHelper.register { didResolverHelper }
    let validUntil = Date(timeIntervalSince1970: 4_000_000_000)
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: payload, status: .valid)])
    credential.validUntil = validUntil

    let created = try await repository.create(verifiableCredential: credential)

    #expect(created.status == .businessExpired)
    #expect(created.validUntil == validUntil)
  }

  @Test
  func getAllDeferredCredentials_returnsSortedByDisplayOrder() async throws {
    let rejected = try await createAndRead(
      deferredCredential: makeDeferredCredential(transactionId: "rejected", progressionState: .invalid))
    let inProgress = try await createAndRead(
      deferredCredential: makeDeferredCredential(transactionId: "in-progress", progressionState: .inProgress))
    _ = try await repository.create(verifiableCredential: .Mock.sample)

    let credentials = try await repository.getAllDeferredCredentials()

    #expect(credentials.map(\.id) == [inProgress.id, rejected.id])
    #expect(credentials.map(\.progressionState) == [.inProgress, .invalid])
  }

  // MARK: Private

  private func makeMetadataDeferredCredential() throws -> DeferredCredential {
    try DeferredCredential(
      transactionId: "tx-\(UUID().uuidString)",
      format: formatMock,
      issuerUrl: issuerUrl,
      selectedConfigurationId: CredentialIssuerMetadata.Mock.sampleConfigurationId,
      authentication: CredentialAuthentication(accessToken: "access-token"),
      media: [Self.jsonMetadataMedia(CredentialIssuerMetadata.Mock.sampleData)])
  }
}
