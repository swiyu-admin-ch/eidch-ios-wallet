import BITCore
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnyCredentialFormat
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITOca
@testable import BITOpenID

@Suite(.container)
struct CredentialRendererTests {

  // MARK: Lifecycle

  init() {
    let ocaRenderer = OcaRendererProtocolSpy()
    let metadataRenderer = MetadataRendererProtocolSpy()
    let createAnyCredentialUseCase = CreateAnyCredentialUseCaseProtocolSpy()
    ocaRenderer.displaysFromReturnValue = [Self.ocaDisplay]
    ocaRenderer.clustersForFormatOcaBundleReturnValue = [Self.cluster]
    metadataRenderer.displaysForReturnValue = [Self.metadataDisplay]
    metadataRenderer.clustersForConfigurationReturnValue = [Self.cluster]
    let decodedCredential = AnyCredentialSpy()
    decodedCredential.getClaimsJSONReturnValue = ["firstName": "Ada", "vct": Self.decodedVct]
    createAnyCredentialUseCase.executeFromFormatReturnValue = decodedCredential

    Container.shared.ocaRenderer.register { ocaRenderer }
    Container.shared.metadataRenderer.register { metadataRenderer }
    Container.shared.createAnyCredentialUseCase.register { createAnyCredentialUseCase }

    self.ocaRenderer = ocaRenderer
    self.metadataRenderer = metadataRenderer
    self.createAnyCredentialUseCase = createAnyCredentialUseCase
    renderer = CredentialRenderer()
  }

  // MARK: Internal

  struct RenderingCase: Sendable, CustomTestStringConvertible {
    var ocaBundle: Data?
    var selectedConfigurationId: String? = CredentialIssuerMetadata.Mock.sampleConfigurationId
    var hasMetadata = true
    var hasPayload = true
    var templated = false

    var testDescription: String {
      "oca: \(ocaBundle != nil), configuration: \(selectedConfigurationId ?? "none"), metadata: \(hasMetadata), payload: \(hasPayload), templated: \(templated)"
    }
  }

  @Test
  func render_ocaBundle_returnsTheOcaDisplays() async throws {
    let rendering = try await renderer.render(credential(ocaBundle: OcaBundle.Mock.chasseralData))

    #expect(rendering.displays == [Self.ocaDisplay])
    #expect(!metadataRenderer.displaysForCalled)
  }

  @Test
  func render_noOcaBundle_returnsTheMetadataDisplays() async throws {
    let rendering = try await renderer.render(credential())

    #expect(rendering.displays == [Self.metadataDisplay])
  }

  @Test
  func render_corruptOcaBundle_fallsBackToMetadataDisplays() async throws {
    let rendering = try await renderer.render(credential(ocaBundle: Data("not an oca bundle".utf8)))

    #expect(rendering.displays == [Self.metadataDisplay])
  }

  @Test
  func render_noSelectedConfiguration_usesTheOnlyConfiguration() async throws {
    let rendering = try await renderer.render(credential(selectedConfigurationId: nil, presentablePayload: Self.payload))

    #expect(rendering.displays == [Self.metadataDisplay])
    #expect(!createAnyCredentialUseCase.executeFromFormatCalled)
  }

  @Test
  func render_noSelectedConfiguration_matchesTheConfigurationByVct() async throws {
    let metadata = try CredentialIssuerMetadata.Mock.sampleDataWithTwoConfigurations(matchingVct: Self.decodedVct)

    let rendering = try await renderer.render(credential(metadata: metadata, selectedConfigurationId: nil, presentablePayload: Self.payload))

    #expect(rendering.displays == [Self.metadataDisplay])
    let configuration = metadataRenderer.displaysForReceivedConfiguration as? CredentialIssuerMetadata.VcSdJwtCredentialConfigurationSupported
    #expect(configuration?.vct == Self.decodedVct)
  }

  @Test
  func render_noSelectedConfigurationAndNoMatchingVct_returnsNoDisplays() async throws {
    let metadata = try CredentialIssuerMetadata.Mock.sampleDataWithTwoConfigurations(matchingVct: "unknown-vct")

    let rendering = try await renderer.render(credential(metadata: metadata, selectedConfigurationId: nil, presentablePayload: Self.payload))

    #expect(rendering.displays.isEmpty)
  }

  @Test
  func render_unknownConfiguration_returnsNoDisplays() async throws {
    let rendering = try await renderer.render(credential(selectedConfigurationId: "unknown"))

    #expect(rendering.displays.isEmpty)
  }

  @Test
  func render_tp2Statement_namesTheIssuer() async throws {
    let statement = CredentialMedia.mock(Data(IdentityTrustStatementJWT.Mock.entityNamesJws.utf8), mimeType: MimeType.jwt.rawValue, kind: .identityTrustStatement)

    let rendering = try await renderer.render(credential(metadata: CredentialIssuerMetadata.Mock.sampleDataWithoutStatement(), identityTrustStatement: statement))

    #expect(rendering.issuerDisplays.map(\.name) == ["de-CH entityName", "EN entityName"])
  }

  @Test
  func render_storedStatement_winsOverTheEmbeddedOne() async throws {
    let statement = CredentialMedia.mock(Data(IdentityTrustStatementJWT.Mock.entityNamesJws.utf8), mimeType: MimeType.jwt.rawValue, kind: .identityTrustStatement)

    let rendering = try await renderer.render(credential(identityTrustStatement: statement))

    #expect(rendering.issuerDisplays.map(\.name) == ["de-CH entityName", "EN entityName"])
  }

  @Test
  func render_embeddedStatement_namesTheIssuer() async throws {
    let rendering = try await renderer.render(credential())

    #expect(rendering.issuerDisplays.map(\.name) == CredentialIssuerMetadata.Mock.sampleStatementEntityNames)
  }

  @Test
  func render_noStatement_usesTheMetadataIssuerDisplays() async throws {
    let rendering = try await renderer.render(credential(metadata: CredentialIssuerMetadata.Mock.sampleDataWithoutStatement()))

    #expect(rendering.issuerDisplays.map(\.name) == CredentialIssuerMetadata.Mock.sampleIssuerNames)
  }

  @Test
  func issuerDisplays_storedStatement_namesTheIssuer() throws {
    let statement = CredentialMedia.mock(Data(IdentityTrustStatementJWT.Mock.entityNamesJws.utf8), mimeType: MimeType.jwt.rawValue, kind: .identityTrustStatement)
    let media = try credential(metadata: CredentialIssuerMetadata.Mock.sampleDataWithoutStatement(), identityTrustStatement: statement).media

    let displays = renderer.issuerDisplays(of: media)

    #expect(displays.map(\.name) == ["de-CH entityName", "EN entityName"])
  }

  @Test
  func issuerDisplays_noStatement_usesTheMetadataIssuerDisplays() throws {
    let media = try credential(metadata: CredentialIssuerMetadata.Mock.sampleDataWithoutStatement()).media

    let displays = renderer.issuerDisplays(of: media)

    #expect(displays.map(\.name) == CredentialIssuerMetadata.Mock.sampleIssuerNames)
  }

  @Test
  func render_summaryTemplate_isResolvedFromThePayload() async throws {
    ocaRenderer.displaysFromReturnValue = [Self.templatedDisplay]

    let rendering = try await renderer.render(credential(ocaBundle: OcaBundle.Mock.chasseralData, presentablePayload: Self.payload))

    #expect(rendering.displays.map(\.summary) == ["Ada"])
    #expect(createAnyCredentialUseCase.executeFromFormatReceivedArguments?.payload == Self.payload)
  }

  @Test
  func render_summaryWithoutTemplate_doesNotDecodeThePayload() async throws {
    let rendering = try await renderer.render(credential(presentablePayload: Self.payload))

    #expect(rendering.displays.map(\.summary) == ["metadata summary"])
    #expect(!createAnyCredentialUseCase.executeFromFormatCalled)
  }

  @Test
  func render_undecodablePayload_keepsTheSummaryTemplate() async throws {
    metadataRenderer.displaysForReturnValue = [Self.templatedDisplay]
    createAnyCredentialUseCase.executeFromFormatThrowableError = CredentialRendererTestError()

    let rendering = try await renderer.render(credential(presentablePayload: Self.payload))

    #expect(rendering.displays.map(\.summary) == [Self.templatedDisplay.summary])
  }

  @Test
  func render_vctAndSummaryTemplate_decodesThePayloadOnce() async throws {
    metadataRenderer.displaysForReturnValue = [Self.templatedDisplay]
    let metadata = try CredentialIssuerMetadata.Mock.sampleDataWithTwoConfigurations(matchingVct: Self.decodedVct)

    let rendering = try await renderer.render(credential(metadata: metadata, selectedConfigurationId: nil, presentablePayload: Self.payload))

    #expect(rendering.displays.map(\.summary) == ["Ada"])
    #expect(createAnyCredentialUseCase.executeFromFormatCallsCount == 1)
  }

  @Test
  func renderWithClaims_ocaBundle_rendersTheCardAndTheClustersFromOneDecode() async throws {
    let ocaBundler = Container.shared.ocaBundler()
    let ocaBundlerSpy = OcaBundlerProtocolSpy()
    ocaBundlerSpy.createOcaBundleClosure = { try ocaBundler.createOcaBundle($0) }
    Container.shared.ocaBundler.register { ocaBundlerSpy }
    ocaRenderer.displaysFromReturnValue = [Self.templatedDisplay]

    let rendering = try await CredentialRenderer().renderWithClaims(credential(ocaBundle: OcaBundle.Mock.chasseralData, presentablePayload: Self.payload))

    #expect(rendering.displays.map(\.summary) == ["Ada"])
    #expect(rendering.clusters == [Self.cluster])
    #expect(createAnyCredentialUseCase.executeFromFormatCallsCount == 1)
    #expect(ocaBundlerSpy.createOcaBundleCallsCount == 1)
    #expect(ocaRenderer.clustersForFormatOcaBundleCallsCount == 1)
    #expect(!metadataRenderer.clustersForConfigurationCalled)
  }

  @Test
  func renderWithClaims_decodingAnItem_decodesThatItemOnly() async throws {
    var credential = try credential(presentablePayload: Self.payload)
    let other = BundleItem(payload: Data("other payload".utf8))
    credential.bundleItems.append(other)

    let rendering = try await renderer.renderWithClaims(credential, decoding: other)

    #expect(createAnyCredentialUseCase.executeFromFormatReceivedInvocations.map(\.payload) == [other.payload])
    #expect(rendering.clusters == [Self.cluster])
  }

  @Test
  func renderWithClaims_decodingNoItem_rendersTheCardWithoutClusters() async throws {
    let rendering = try await renderer.renderWithClaims(credential(presentablePayload: Self.payload), decoding: nil)

    #expect(!createAnyCredentialUseCase.executeFromFormatCalled)
    #expect(rendering.clusters.isEmpty)
  }

  @Test
  func renderWithClaims_metadataMatchedByVct_decodesThePayloadOnce() async throws {
    metadataRenderer.displaysForReturnValue = [Self.templatedDisplay]
    let metadata = try CredentialIssuerMetadata.Mock.sampleDataWithTwoConfigurations(matchingVct: Self.decodedVct)

    let rendering = try await renderer.renderWithClaims(credential(metadata: metadata, selectedConfigurationId: nil, presentablePayload: Self.payload))

    #expect(rendering.displays.map(\.summary) == ["Ada"])
    #expect(rendering.clusters == [Self.cluster])
    #expect(createAnyCredentialUseCase.executeFromFormatCallsCount == 1)
    #expect(metadataRenderer.clustersForConfigurationCallsCount == 1)
  }

  @Test(arguments: [
    RenderingCase(ocaBundle: OcaBundle.Mock.chasseralData),
    RenderingCase(templated: true),
    RenderingCase(ocaBundle: OcaBundle.Mock.chasseralData, templated: true),
    RenderingCase(selectedConfigurationId: nil),
    RenderingCase(selectedConfigurationId: "unknown"),
    RenderingCase(hasMetadata: false),
    RenderingCase(hasPayload: false, templated: true),
  ])
  func renderWithClaims_rendersTheSameCardAsRender(_ renderingCase: RenderingCase) async throws {
    if renderingCase.templated {
      ocaRenderer.displaysFromReturnValue = [Self.templatedDisplay]
      metadataRenderer.displaysForReturnValue = [Self.templatedDisplay]
    }
    let credential = try credential(
      ocaBundle: renderingCase.ocaBundle,
      selectedConfigurationId: renderingCase.selectedConfigurationId,
      hasMetadata: renderingCase.hasMetadata,
      presentablePayload: renderingCase.hasPayload ? Self.payload : nil)

    let card = await renderer.render(credential)
    let rendering = try await renderer.renderWithClaims(credential)

    #expect(Self.cardWithoutIds(rendering) == Self.cardWithoutIds(card))
  }

  @Test
  func render_keepsTheStoredFieldsAndTheClaims() async throws {
    var credential = try credential(presentablePayload: Self.payload)
    credential.clusters = [Self.cluster]

    let rendering = await renderer.render(credential)

    #expect(rendering.id == credential.id)
    #expect(rendering.media == credential.media)
    #expect(rendering.clusters == [Self.cluster])
  }

  @Test
  func render_deferredCredential_rendersTheCardWithoutDecoding() async throws {
    let metadata = try CredentialMedia.mock(CredentialIssuerMetadata.Mock.jws(from: CredentialIssuerMetadata.Mock.sampleData), mimeType: MimeType.jwt.rawValue)
    let credential = try DeferredCredential(
      transactionId: "transaction",
      format: .vcSdJwt,
      issuerUrl: #require(URL(string: "https://issuer.example.ch")),
      selectedConfigurationId: CredentialIssuerMetadata.Mock.sampleConfigurationId,
      authentication: CredentialAuthentication(accessToken: "access-token"),
      media: [metadata])

    let rendering = await renderer.render(credential)

    #expect(rendering.displays == [Self.metadataDisplay])
    #expect(rendering.issuerDisplays.map(\.name) == CredentialIssuerMetadata.Mock.sampleStatementEntityNames)
    #expect(!createAnyCredentialUseCase.executeFromFormatCalled)
  }

  @Test
  func renderWithClaims_noRenderingMedia_doesNotDecodeThePayload() async throws {
    let rendering = try await renderer.renderWithClaims(credential(hasMetadata: false, presentablePayload: Self.payload))

    #expect(rendering.displays.isEmpty)
    #expect(rendering.clusters.isEmpty)
    #expect(!createAnyCredentialUseCase.executeFromFormatCalled)
  }

  @Test
  func renderWithClaims_noPresentablePayload_rendersTheCardWithoutClusters() async throws {
    let rendering = try await renderer.renderWithClaims(credential())

    #expect(rendering.displays == [Self.metadataDisplay])
    #expect(rendering.clusters.isEmpty)
    #expect(!createAnyCredentialUseCase.executeFromFormatCalled)
  }

  @Test
  func renderWithClaims_unknownConfiguration_rendersNoClusters() async throws {
    let rendering = try await renderer.renderWithClaims(credential(selectedConfigurationId: "unknown", presentablePayload: Self.payload))

    #expect(rendering.displays.isEmpty)
    #expect(rendering.clusters.isEmpty)
  }

  @Test
  func renderWithClaims_undecodablePayload_throws() async throws {
    createAnyCredentialUseCase.executeFromFormatThrowableError = CredentialRendererTestError()

    await #expect(throws: CredentialRendererTestError.self) {
      _ = try await renderer.renderWithClaims(credential(presentablePayload: Self.payload))
    }
  }

  @Test
  func renderWithClaims_clusterGenerationFails_throws() async throws {
    metadataRenderer.clustersForConfigurationThrowableError = CredentialRendererTestError()

    await #expect(throws: CredentialRendererTestError.self) {
      _ = try await renderer.renderWithClaims(credential(presentablePayload: Self.payload))
    }
  }

  @Test
  func renderWithClaims_credentialJson_rendersTheDisplayedClaimsWithoutDecodingThePayload() async throws {
    let rendering = try await renderer.renderWithClaims(credential(presentablePayload: Self.payload, credentialJson: Self.credentialJson))

    #expect(rendering.clusters == [Self.cluster])
    #expect(!createAnyCredentialUseCase.executeFromFormatCalled)
    let claims = try #require(metadataRenderer.clustersForConfigurationReceivedArguments?.claims)
    #expect(Set(claims.keys) == ["firstName"])
  }

  @Test
  func renderWithClaims_credentialJson_matchesTheConfigurationByItsVct() async throws {
    let metadata = try CredentialIssuerMetadata.Mock.sampleDataWithTwoConfigurations(matchingVct: Self.credentialJsonVct)

    let rendering = try await renderer.renderWithClaims(credential(
      metadata: metadata,
      selectedConfigurationId: nil,
      presentablePayload: Self.payload,
      credentialJson: Self.credentialJson))

    #expect(rendering.displays == [Self.metadataDisplay])
    let configuration = metadataRenderer.displaysForReceivedConfiguration as? CredentialIssuerMetadata.VcSdJwtCredentialConfigurationSupported
    #expect(configuration?.vct == Self.credentialJsonVct)
    #expect(!createAnyCredentialUseCase.executeFromFormatCalled)
  }

  @Test
  func renderWithClaims_unreadableCredentialJson_throws() async throws {
    await #expect(throws: CredentialJsonError.unreadableClaims) {
      _ = try await renderer.renderWithClaims(credential(presentablePayload: Self.payload, credentialJson: Data("[]".utf8)))
    }
  }

  @Test
  func render_summaryTemplate_isResolvedFromTheCredentialJson() async throws {
    ocaRenderer.displaysFromReturnValue = [Self.templatedDisplay]

    let rendering = try await renderer.render(credential(
      ocaBundle: OcaBundle.Mock.chasseralData,
      presentablePayload: Self.payload,
      credentialJson: Self.credentialJson))

    #expect(rendering.displays.map(\.summary) == ["Ada"])
    #expect(!createAnyCredentialUseCase.executeFromFormatCalled)
    #expect(ocaRenderer.clustersForFormatOcaBundleReceivedArguments?.format == .vcSdJwt)
  }

  // MARK: Private

  private struct CredentialRendererTestError: Error {}

  private static let decodedVct = "decoded-vct"
  private static let credentialJsonVct = "credential-json-vct"
  private static let credentialJson = Data(#"{"firstName":"Ada","iss":"did:example:issuer","vct":"credential-json-vct"}"#.utf8)

  private static let ocaDisplay = CredentialDisplay(name: "oca", locale: "de-CH", summary: "oca summary")
  private static let metadataDisplay = CredentialDisplay(name: "metadata", locale: "de-CH", summary: "metadata summary")
  private static let templatedDisplay = CredentialDisplay(name: "templated", locale: "de-CH", summary: #"{{["firstName"]}}"#)
  private static let cluster = CredentialClaimCluster(claims: [CredentialClaim(path: [.string("firstName")], value: "Ada")])
  private static let payload = Data("payload".utf8)
  private static let displayId = UUID()

  private let ocaRenderer: OcaRendererProtocolSpy
  private let metadataRenderer: MetadataRendererProtocolSpy
  private let createAnyCredentialUseCase: CreateAnyCredentialUseCaseProtocolSpy
  private let renderer: CredentialRenderer

  private static func cardWithoutIds(_ credential: VerifiableCredential) -> VerifiableCredential {
    var card = credential
    card.displays = credential.displays.map { display in
      var display = display
      display.id = displayId
      return display
    }
    card.issuerDisplays = credential.issuerDisplays.map { display in
      var display = display
      display.id = displayId
      return display
    }
    card.clusters = []
    return card
  }

  private func credential(
    ocaBundle: Data? = nil,
    metadata: Data? = nil,
    selectedConfigurationId: String? = CredentialIssuerMetadata.Mock.sampleConfigurationId,
    identityTrustStatement: CredentialMedia? = nil,
    hasMetadata: Bool = true,
    presentablePayload: Data? = nil,
    credentialJson: Data? = nil) throws
    -> VerifiableCredential
  {
    let bundleItem = presentablePayload.map { BundleItem(payload: $0) }
    let media = try [
      ocaBundle.map { CredentialMedia.mock($0, mimeType: MimeType.json.rawValue, kind: .ocaBundle) },
      hasMetadata
        ? CredentialMedia.mock(CredentialIssuerMetadata.Mock.jws(from: metadata ?? CredentialIssuerMetadata.Mock.sampleData), mimeType: MimeType.jwt.rawValue)
        : nil,
      identityTrustStatement,
      credentialJson.map { CredentialMedia.mock($0, mimeType: MimeType.json.rawValue, kind: .credentialJson) },
    ].compactMap { $0 }
    return try VerifiableCredential(
      bundleItems: bundleItem.map { [$0] } ?? [],
      nextPresentableBundleItemId: bundleItem?.id ?? UUID(),
      format: .vcSdJwt,
      issuerUrl: #require(URL(string: "https://issuer.example.ch")),
      selectedConfigurationId: selectedConfigurationId,
      issuer: "did:example:issuer",
      authentication: CredentialAuthentication(accessToken: "access-token"),
      media: media)
  }
}
