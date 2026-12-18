import BITClaimsPathPointer
import BITCore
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

// MARK: - ActivityCredentialRendererTests

@Suite(.container, .serialized)
struct ActivityCredentialRendererTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())

    let credentialRenderer = CredentialRendererProtocolSpy()
    credentialRenderer.renderVerifiableCredentialClosure = { credential in
      var rendered = credential
      rendered.displays = [Self.display]
      return rendered
    }
    credentialRenderer.renderWithClaimsClosure = { credential in
      var rendered = credential
      rendered.displays = [Self.display]
      rendered.clusters = [Self.personCluster, Self.addressCluster]
      return rendered
    }
    Container.shared.credentialRenderer.register { credentialRenderer }
    self.credentialRenderer = credentialRenderer

    let item = BatchItemEntity.Mock.create(payload: Self.payload, statusListState: .valid)
    let otherItem = BatchItemEntity.Mock.create(payload: Data("other".utf8))
    itemId = item.id
    let batch = try BatchEntity.Mock.create(format: .vcSdJwt, items: [otherItem, item], media: [
      MediaEntity.validated(data: Data(#"{"oca":true}"#.utf8), type: .ocaBundle, mimeType: MimeType.json.rawValue),
    ])
    let credential = try CredentialEntity.Mock.create(issuerUrl: "https://issuer.example.ch", issuerDid: Self.issuerDid, batches: [batch])
    credentialId = credential.id

    renderer = ActivityCredentialRenderer()
  }

  // MARK: Internal

  @Test
  func noClaimPaths_rendersTheCardOnly() async throws {
    let rendered = try await renderer(batchItemId: itemId, claimPaths: [], status: .revoked)

    #expect(rendered.id == credentialId)
    #expect(rendered.displays == [Self.display])
    #expect(rendered.clusters.isEmpty)
    #expect(rendered.statusListState == .revoked)
    #expect(rendered.environment == TrustEnvironment(did: Self.issuerDid))
    #expect(!credentialRenderer.renderWithClaimsCalled)
  }

  @Test
  func noClaimPaths_rendersTheGivenItemOfItsBatch() async throws {
    _ = try await renderer(batchItemId: itemId, claimPaths: [], status: .suspended)

    let credential = try #require(credentialRenderer.renderVerifiableCredentialReceivedCredential)
    #expect(credential.id == credentialId)
    #expect(credential.issuer == Self.issuerDid)
    #expect(credential.format == .vcSdJwt)
    #expect(credential.displayBundleItem?.id == itemId)
    #expect(credential.displayBundleItem?.payload == Self.payload)
    #expect(credential.displayBundleItem?.status == .suspended)
    #expect(credential.media.map(\.kind) == [.ocaBundle])
  }

  @Test
  func claimPaths_keepOnlyThePresentedClaims() async throws {
    let paths = [ClaimsPathPointer.firstName]

    let rendered = try await renderer(batchItemId: itemId, claimPaths: paths, status: .valid)

    #expect(rendered.clusters.map(\.path) == [Self.personCluster.path])
    #expect(rendered.clusters.flatMap(\.claims).map(\.path) == [.firstName])
    #expect(rendered.statusListState == .valid)
    #expect(credentialRenderer.renderWithClaimsReceivedCredential?.displayBundleItem?.id == itemId)
  }

  @Test
  func claimPaths_pointingAtACluster_keepTheWholeCluster() async throws {
    let paths = [ClaimsPathPointer.address]

    let rendered = try await renderer(batchItemId: itemId, claimPaths: paths, status: .valid)

    #expect(rendered.clusters.map(\.path) == [Self.addressCluster.path])
    #expect(rendered.clusters.flatMap(\.claims).count == Self.addressCluster.claims.count)
  }

  @Test
  func claimPaths_renderingFails_throws() async {
    credentialRenderer.renderWithClaimsThrowableError = TestError.failed

    await #expect(throws: TestError.failed) {
      try await renderer(batchItemId: itemId, claimPaths: [ClaimsPathPointer.firstName], status: .valid)
    }
  }

  @Test
  func unknownItem_throws() async {
    await #expect(throws: ActivityRenderingError.batchItemNotFound) {
      try await renderer(batchItemId: UUID(), claimPaths: [], status: .valid)
    }
  }

  // MARK: Private

  private enum TestError: Error {
    case failed
  }

  private static let issuerDid = "did:example:issuer"
  private static let payload = Data("payload".utf8)
  private static let display = CredentialDisplay(name: "Card", locale: "de-CH")
  private static let personCluster = CredentialClaimCluster(claims: [
    CredentialClaim(path: .firstName, value: "Ada"),
    CredentialClaim(path: [.string("lastName")], value: "Lovelace"),
  ])
  private static let addressCluster = CredentialClaimCluster(path: .address, claims: [
    CredentialClaim(path: [.string("address"), .string("street")], value: "Main"),
    CredentialClaim(path: [.string("address"), .string("city")], value: "Bern"),
  ])

  private let realm: Realm
  private let itemId: UUID
  private let credentialId: UUID
  private let credentialRenderer: CredentialRendererProtocolSpy
  private let renderer: ActivityCredentialRenderer
}

extension ClaimsPathPointer {
  fileprivate static let firstName: ClaimsPathPointer = [.string("firstName")]
  fileprivate static let address: ClaimsPathPointer = [.string("address")]
}
