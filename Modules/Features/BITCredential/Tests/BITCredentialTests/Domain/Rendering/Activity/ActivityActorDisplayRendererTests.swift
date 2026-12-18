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

// MARK: - ActivityActorDisplayRendererTests

@Suite(.container, .serialized)
struct ActivityActorDisplayRendererTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())

    let credentialRenderer = CredentialRendererProtocolSpy()
    credentialRenderer.issuerDisplaysOfReturnValue = [Self.issuerDisplay]
    Container.shared.credentialRenderer.register { credentialRenderer }
    self.credentialRenderer = credentialRenderer

    let batch = try BatchEntity.Mock.create(media: [
      MediaEntity.validated(data: Data(IdentityTrustStatementJWT.Mock.entityNamesJws.utf8), type: .identityTrustStatement, mimeType: MimeType.jwt.rawValue),
    ])
    batchId = batch.id
    _ = try CredentialEntity.Mock.create(batches: [batch])

    renderer = ActivityActorDisplayRenderer()
  }

  // MARK: Internal

  @Test
  func issuerDisplays_rendersTheBatchMedia() async throws {
    let displays = try await renderer.issuerDisplays(batchId: batchId)

    #expect(displays == [ActivityActorDisplay(name: "Issuer", locale: "de-CH", image: Self.logo)])
    #expect(credentialRenderer.issuerDisplaysOfReceivedMedia?.map(\.kind) == [.identityTrustStatement])
    #expect(credentialRenderer.issuerDisplaysOfReceivedMedia?.map(\.data) == [Data(IdentityTrustStatementJWT.Mock.entityNamesJws.utf8)])
  }

  @Test
  func issuerDisplays_unknownBatch_throws() async {
    await #expect(throws: ActivityRenderingError.batchNotFound) {
      try await renderer.issuerDisplays(batchId: UUID())
    }
  }

  @Test
  func verifierDisplays_trustedRequest_usesTheEntityNamesAndTheClientLogos() async throws {
    let displays = try await renderer.verifierDisplays(requestObject: Self.requestObject(AuthorizationRequestJWS.Mock.sampleData))

    #expect(displays.map(\.locale) == ["", "de", "de-CH", "en", "en-US"])
    let german = try #require(displays.first { $0.locale == "de" })
    #expect(german.name == "entityName de-CH")
    #expect(try String(data: #require(german.image), encoding: .utf8) == "DE_logoUri")
  }

  @Test
  func verifierDisplays_invalidRequest_throws() async {
    await #expect(throws: (any Error).self) {
      try await renderer.verifierDisplays(requestObject: Data("not a request".utf8))
    }
  }

  // MARK: Private

  private static let logo = Data("logo".utf8)
  private static let issuerDisplay = CredentialIssuerDisplay(locale: "de-CH", name: "Issuer", image: logo)

  private let realm: Realm
  private let batchId: UUID
  private let credentialRenderer: CredentialRendererProtocolSpy
  private let renderer: ActivityActorDisplayRenderer

  private static func requestObject(_ payload: Data) -> Data {
    let header = Data(#"{"alg":"ES256","typ":"oauth-authz-req+jwt"}"#.utf8)
    return Data([header, payload, Data("signature".utf8)].map { $0.base64URLEncodedString() }.joined(separator: ".").utf8)
  }
}
