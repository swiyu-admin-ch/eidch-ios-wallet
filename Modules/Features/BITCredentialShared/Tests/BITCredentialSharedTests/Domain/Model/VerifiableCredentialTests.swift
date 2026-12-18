import BITCore
import FactoryKit
import XCTest
@testable import BITAnyCredentialFormat
@testable import BITCredentialShared
@testable import BITCrypto
@testable import BITEntities
@testable import BITTestingCore

// swiftlint:disable force_unwrapping

// MARK: - CredentialTests

final class VerifiableCredentialTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    Container.shared.reset()
  }

  func testInit_swiyuDid_returnsSwiyuCredential() throws {
    for didMethod in ["tdw", "webvh"] {
      let issuer = "did:\(didMethod):mock=:identifier-reg.trust-infra.swiyu.admin.ch:api:v1:did:123"

      let credential = try VerifiableCredential(
        progressionState: .accepted,
        bundleItems: [BundleItem(payload: XCTUnwrap("payload".data(using: .utf8)))],
        nextPresentableBundleItemId: UUID(),
        format: .vcSdJwt,
        issuerUrl: issuerUrl,
        issuer: issuer,
        authentication: CredentialAuthentication(accessToken: "accessToken"))

      XCTAssertEqual(credential.environment, .swiyu, "didMethod: \(didMethod)")
    }
  }

  func testInit_swiyuIntDid_returnsExternalCredential() throws {
    for didMethod in ["tdw", "webvh"] {
      let issuer = "did:\(didMethod):mock=:identifier-reg.trust-infra.swiyu-int.admin.ch:api:v1:did:123"

      let credential = try VerifiableCredential(
        progressionState: .accepted,
        bundleItems: [BundleItem(payload: XCTUnwrap("payload".data(using: .utf8)))],
        nextPresentableBundleItemId: UUID(),
        format: .vcSdJwt,
        issuerUrl: issuerUrl,
        issuer: issuer,
        authentication: CredentialAuthentication(accessToken: "accessToken"))

      XCTAssertEqual(credential.environment, .external, "didMethod: \(didMethod)")
    }
  }

  func testInit_externalDid_returnsExternalCredential() throws {
    let issuer = "did:tdw:mock=:identifier-reg.trust-infra.example.ch:api:v1:did:123"

    let credential = try VerifiableCredential(
      progressionState: .accepted,
      bundleItems: [BundleItem(payload: XCTUnwrap("payload".data(using: .utf8)))],
      nextPresentableBundleItemId: UUID(),
      format: .vcSdJwt,
      issuerUrl: issuerUrl,
      issuer: issuer,
      authentication: CredentialAuthentication(accessToken: "accessToken"))

    XCTAssertEqual(credential.environment, .external)
  }

  func testFindDisplay_additionalDisplays_notAvailable() {
    let unmanagedCode = "cz"
    Container.shared.preferredUserLocales.register { [unmanagedCode] }
    let credential = VerifiableCredential.Mock.otherSampleDisplaysAdditional
    let expectedLanguageCode = "en"

    assertDisplays(credential: credential, expectedLanguageCode: expectedLanguageCode)
  }

  func testFindDisplay_appDefaultDisplays() {
    Container.shared.preferredUserLocales.register { [UserLocale.LocaleIdentifier.swissItalian.rawValue] }
    let credential = VerifiableCredential.Mock.sampleDisplaysAppDefault
    let expectedLanguageCode = "en"

    assertDisplays(credential: credential, expectedLanguageCode: expectedLanguageCode)
  }

  func testFindDisplay_fallbackDisplays() {
    Container.shared.preferredUserLocales.register { [UserLocale.LocaleIdentifier.swissItalian.rawValue] }
    let credential = VerifiableCredential.Mock.sampleDisplaysFallback
    let expectedLanguageCode = "en"

    assertDisplays(credential: credential, expectedLanguageCode: expectedLanguageCode)
  }

  func testFindDisplay_unsupportedDisplays() {
    Container.shared.preferredUserLocales.register { [UserLocale.LocaleIdentifier.swissItalian.rawValue] }
    let credential = VerifiableCredential.Mock.sampleDisplaysUnsupported

    let claims = credential.clusters.first?.claims ?? []
    for claim in claims {
      let claimDisplay = claim.preferredDisplay
      XCTAssertNotNil(claimDisplay)
    }
  }

  func testFindDisplay_emptyDisplays() {
    Container.shared.preferredUserLocales.register { [UserLocale.LocaleIdentifier.swissItalian.rawValue] }
    let credential = VerifiableCredential.Mock.sampleDisplaysEmpty

    let claims = credential.clusters.first?.claims ?? []
    for claim in claims {
      let claimDisplay = claim.preferredDisplay
      XCTAssertEqual(claimDisplay.name, claim.path.stringValue)
    }
  }

  func testInitFromEntity_presentableItem_isAlsoTheDisplayedItem() throws {
    let unknown = BatchItemEntity.Mock.create(statusListState: .unknown)
    let valid = BatchItemEntity.Mock.create(statusListState: .valid, presentationCount: 2)
    let credential = try VerifiableCredential(makeEntity(BatchEntity.Mock.create(validUntil: date(50), items: [unknown, valid])))

    XCTAssertEqual(credential.nextPresentableBundleItemId, valid.id)
    XCTAssertEqual(credential.displayBundleItem, credential.presentableBundleItem)
    XCTAssertEqual(credential.status, .valid)
  }

  func testInitFromEntity_withoutIssuerDid_throws() {
    let entity = makeEntity(BatchEntity.Mock.create(validUntil: date(50), items: [BatchItemEntity.Mock.create(statusListState: .valid)]))
    entity.issuerDid = nil

    XCTAssertThrowsError(try VerifiableCredential(entity))
  }

  func testInitFromEntity_expiredBatch_isDisplayedButNotPresentable() throws {
    let item = BatchItemEntity.Mock.create(statusListState: .valid)
    let credential = try VerifiableCredential(makeEntity(BatchEntity.Mock.create(validUntil: date(5), items: [item])))

    XCTAssertNil(credential.nextPresentableBundleItemId)
    XCTAssertNil(credential.presentableBundleItem)
    XCTAssertEqual(credential.displayBundleItem?.id, item.id)
    XCTAssertEqual(credential.status, .expired)
  }

  func testInitFromEntity_notYetValidBatch_isDisplayedButNotPresentable() throws {
    let item = BatchItemEntity.Mock.create(statusListState: .valid)
    let credential = try VerifiableCredential(makeEntity(BatchEntity.Mock.create(validFrom: date(1_000_000), items: [item])))

    XCTAssertNil(credential.presentableBundleItem)
    XCTAssertEqual(credential.displayBundleItem?.id, item.id)
    XCTAssertEqual(credential.status, .notYetValid)
  }

  func testInitFromEntity_validFromWithinTheDateBuffer_isPresentedAndDisplayed() throws {
    let olderItem = BatchItemEntity.Mock.create(statusListState: .valid)
    let item = BatchItemEntity.Mock.create(statusListState: .valid)
    let older = BatchEntity.Mock.create(createdAt: date(1), items: [olderItem])
    let newer = BatchEntity.Mock.create(validFrom: date(20), createdAt: date(2), items: [item])
    let credential = try VerifiableCredential(makeEntity(older, newer))

    XCTAssertEqual(credential.presentableBundleItem?.id, item.id)
    XCTAssertEqual(credential.displayBundleItem, credential.presentableBundleItem)
    XCTAssertEqual(credential.status, .valid)
  }

  func testInitFromEntity_unacceptedBatch_isDisplayedButNotPresentable() throws {
    let item = BatchItemEntity.Mock.create(statusListState: .valid)
    let credential = try VerifiableCredential(makeEntity(BatchEntity.Mock.create(state: .notYetAccepted, items: [item])))

    XCTAssertNil(credential.presentableBundleItem)
    XCTAssertEqual(credential.displayBundleItem?.id, item.id)
    XCTAssertEqual(credential.progressionState, .unaccepted)
  }

  func testInitFromEntity_revokedBatch_isDisplayedAsRevoked() throws {
    let item = BatchItemEntity.Mock.create(statusListState: .revoked)
    let credential = try VerifiableCredential(makeEntity(BatchEntity.Mock.create(items: [item])))

    XCTAssertEqual(credential.displayBundleItem?.id, item.id)
    XCTAssertEqual(credential.displayBundleItem, credential.presentableBundleItem)
    XCTAssertTrue(credential.isRevoked)
  }

  func testInitFromEntity_newerExpiredBatch_blocksPresentationAndIsDisplayed() throws {
    let olderItem = BatchItemEntity.Mock.create(statusListState: .valid)
    let newerItem = BatchItemEntity.Mock.create(statusListState: .valid)
    let older = BatchEntity.Mock.create(validUntil: date(50), createdAt: date(1), items: [olderItem])
    let newer = BatchEntity.Mock.create(validUntil: date(5), createdAt: date(2), items: [newerItem])
    let credential = try VerifiableCredential(makeEntity(older, newer))

    XCTAssertNil(credential.presentableBundleItem)
    XCTAssertEqual(credential.displayBundleItem?.id, newerItem.id)
    XCTAssertEqual(credential.bundleItems.map(\.id), [newerItem.id])
  }

  func testInit_withoutDisplayItem_displaysThePresentableItem() throws {
    let item = try BundleItem(payload: XCTUnwrap("payload".data(using: .utf8)))
    let credential = VerifiableCredential(
      bundleItems: [item],
      nextPresentableBundleItemId: item.id,
      format: .vcSdJwt,
      issuerUrl: issuerUrl,
      issuer: "issuer",
      authentication: CredentialAuthentication(accessToken: "accessToken"))

    XCTAssertEqual(credential.displayBundleItem, item)
  }

  // MARK: Private

  private let issuerUrl = URL(string: "https://issuer.domain.ch")!

  private func date(_ seconds: TimeInterval) -> Date {
    Date(timeIntervalSince1970: seconds)
  }

  private func makeEntity(_ batches: BatchEntity...) -> CredentialEntity {
    Container.shared.currentDate.register { Date(timeIntervalSince1970: 10) }
    let entity = CredentialEntity()
    entity.issuerUrl = issuerUrl.absoluteString
    entity.issuerDid = "issuer"
    entity.batches.append(objectsIn: batches)
    return entity
  }

  private func assertDisplays(credential: VerifiableCredential, expectedLanguageCode: UserLanguageCode) {
    let claims = credential.clusters.first?.claims ?? []
    for claim in claims {
      let claimDisplay = claim.preferredDisplay
      XCTAssertTrue(claimDisplay.locale?.starts(with: "\(expectedLanguageCode)-") ?? false)
    }
  }

}

// swiftlint:enable all
