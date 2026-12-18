import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnyCredentialFormat
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITOca
@testable import BITOpenID
@testable import BITTestingCore

// MARK: - OcaCredentialGeneratorTests

@Suite(.container)
struct OcaCredentialGeneratorTests {

  // MARK: Lifecycle

  init() throws {
    let ocaRendererSpy = OcaRendererProtocolSpy()
    ocaRendererSpy.displaysFromReturnValue = Self.displays
    ocaRendererSpy.clustersForFormatOcaBundleReturnValue = [Self.cluster]
    Container.shared.ocaRenderer.register { ocaRendererSpy }

    self.ocaRendererSpy = ocaRendererSpy
    ocaBundleMock = try OcaBundler().createOcaBundle(OcaBundle.Mock.chasseralData)
    generator = OcaCredentialGenerator()
  }

  // MARK: Internal

  @Test
  func generate_returnsCredentialRenderedFromOcaBundle() throws {
    let anyCredential = Self.makeAnyCredential()

    let credential = try generator.generate(
      for: [CredentialWithKeyBinding(credential: anyCredential, keyBinding: Self.credentialKeyBinding)],
      ocaBundle: ocaBundleMock,
      context: Self.credentialGeneratorContextMock)

    assertCredential(credential, selectedKeyBinding: Self.credentialKeyBinding, rawPayload: anyCredential.raw)
    #expect(credential.displays == Self.displays)
    #expect(credential.clusters == [Self.cluster])
    let receivedArguments = ocaRendererSpy.clustersForFormatOcaBundleReceivedArguments
    #expect(receivedArguments.map { NSDictionary(dictionary: $0.claims) } == NSDictionary(dictionary: Self.claimsMock))
    #expect(receivedArguments?.format == Self.formatMock)
    #expect(anyCredential.getClaimsJSONReceivedClaimSet == .nonTechnical)
  }

  @Test
  func generate_clustersFail_throws() {
    ocaRendererSpy.clustersForFormatOcaBundleThrowableError = TestingError.error

    #expect(throws: TestingError.error) {
      try generator.generate(
        for: [CredentialWithKeyBinding(credential: Self.makeAnyCredential(), keyBinding: nil)],
        ocaBundle: ocaBundleMock,
        context: Self.credentialGeneratorContextMock)
    }
  }

  @Test
  func generate_multipleCredentials_returnsCredentialWithMultipleBundleItems() throws {
    let credential = try generator.generate(
      for: [
        CredentialWithKeyBinding(credential: Self.makeAnyCredential(rawPayload: Self.rawPayloadMock1), keyBinding: Self.credentialKeyBinding),
        CredentialWithKeyBinding(credential: Self.makeAnyCredential(rawPayload: Self.rawPayloadMock2), keyBinding: Self.credentialKeyBinding),
      ],
      ocaBundle: ocaBundleMock,
      context: Self.credentialGeneratorContextMock)

    #expect(credential.bundleItems.count == 2)
    #expect(String(data: credential.bundleItems[0].payload, encoding: .utf8) == Self.rawPayloadMock1)
    #expect(credential.bundleItems[0].keyBinding == Self.credentialKeyBinding)
    #expect(String(data: credential.bundleItems[1].payload, encoding: .utf8) == Self.rawPayloadMock2)
    #expect(credential.bundleItems[1].keyBinding == Self.credentialKeyBinding)
  }

  @Test
  func generate_withBatchSize_setsBatchData() throws {
    let context = makeContext(batchSize: 3)

    let credential = try generator.generate(
      for: [CredentialWithKeyBinding(credential: Self.makeAnyCredential(), keyBinding: nil)],
      ocaBundle: ocaBundleMock,
      context: context)

    #expect(credential.batchData == BatchData(batchSize: 3))
  }

  @Test(arguments: [false, true])
  func generate_withAuthentication_setsAuthentication(isDeferred: Bool) throws {
    let context = makeContext(authentication: Self.authenticationMock)

    let authentication: CredentialAuthentication = if isDeferred {
      try generator.generateDeferred(
        Self.deferredCredentialContextMock,
        keyBindings: Self.credentialKeyBindings,
        ocaBundle: ocaBundleMock,
        context: context).authentication
    } else {
      try generator.generate(
        for: [CredentialWithKeyBinding(credential: Self.makeAnyCredential(), keyBinding: nil)],
        ocaBundle: ocaBundleMock,
        context: context).authentication
    }

    #expect(authentication == Self.authenticationMock)
  }

  @Test
  func generateDeferredCredential_returnsDeferredCredential() throws {
    let deferredCredential = try generator.generateDeferred(
      Self.deferredCredentialContextMock,
      keyBindings: Self.credentialKeyBindings,
      ocaBundle: ocaBundleMock,
      context: Self.credentialGeneratorContextMock)

    assertDeferredCredential(
      deferredCredential,
      context: Self.credentialGeneratorContextMock,
      keyBindings: Self.credentialKeyBindings,
      deferredCredentialContext: Self.deferredCredentialContextMock)
  }

  // MARK: Private

  private static let displays = [CredentialDisplay(name: "oca", locale: "de-CH", summary: "oca summary")]
  private static let cluster = CredentialClaimCluster(claims: [CredentialClaim(path: [.string("firstName")], value: "Ada")])

  private static let formatMock = CredentialFormat.vcSdJwt
  private static let issuerMock = "issuer"
  private static let validFromMock = Date()
  private static let validUntilMock = Date()
  private static let rawPayloadMock1 = "rawPayloadMock1"
  private static let rawPayloadMock2 = "rawPayloadMock2"
  private static let deferredCredentialContextMock = DeferredCredentialContext.Mock.sample
  private static let credentialGeneratorContextMock = CredentialGeneratorContext.Mock.sample
  private static let credentialKeyBinding = KeyBinding(id: UUID(), algorithm: "ES512", bindingType: .hardware)
  private static let credentialKeyBindings = [credentialKeyBinding]
  private static let authenticationMock = CredentialAuthentication(accessToken: "access-token", refreshToken: "refresh-token")

  private static var claimsMock: JSON {
    ["given_name": "Ada"]
  }

  private let ocaBundleMock: OcaBundle
  private let ocaRendererSpy: OcaRendererProtocolSpy
  private let generator: OcaCredentialGenerator

  private static func makeAnyCredential(rawPayload: String = "rawPayload") -> AnyCredentialSpy {
    let credential = AnyCredentialSpy()
    credential.format = formatMock
    credential.issuer = issuerMock
    credential.validFrom = validFromMock
    credential.validUntil = validUntilMock
    credential.raw = rawPayload
    credential.getClaimsJSONReturnValue = claimsMock
    return credential
  }

  private func assertCredential(_ credential: VerifiableCredential, selectedKeyBinding: KeyBinding?, rawPayload: String?) {
    let selectedBundleItem = credential.presentableBundleItem

    #expect(credential.id == Self.credentialGeneratorContextMock.credentialId)
    #expect(selectedBundleItem?.status == .unknown)
    #expect(selectedBundleItem?.keyBinding == selectedKeyBinding)
    #expect(String(data: selectedBundleItem?.payload ?? Data(), encoding: .utf8) == rawPayload)
    #expect(credential.format == Self.formatMock)
    #expect(credential.issuerUrl == Self.credentialGeneratorContextMock.issuerUrl)
    #expect(credential.selectedConfigurationId == Self.credentialGeneratorContextMock.credentialConfigurationId)
    #expect(credential.issuer == Self.issuerMock)
    #expect(credential.validFrom == Self.validFromMock)
    #expect(credential.validUntil == Self.validUntilMock)
    #expect(credential.issuerDisplays == Self.credentialGeneratorContextMock.issuerDisplays)
  }

  private func assertDeferredCredential(
    _ deferredCredential: DeferredCredential,
    context: CredentialGeneratorContext,
    keyBindings: [KeyBinding],
    deferredCredentialContext: DeferredCredentialContext)
  {
    #expect(deferredCredential.transactionId == deferredCredentialContext.transactionId)
    #expect(deferredCredential.authentication.accessToken == context.authentication.accessToken)
    #expect(deferredCredential.format == deferredCredentialContext.format)
    #expect(deferredCredential.issuerUrl == context.issuerUrl)
    #expect(deferredCredential.keyBindings == keyBindings)
    #expect(deferredCredential.issuerDisplays == context.issuerDisplays)
    #expect(deferredCredential.authentication.refreshToken == context.authentication.refreshToken)
    #expect(deferredCredential.selectedConfigurationId == context.credentialConfigurationId)
    #expect(deferredCredential.displays == Self.displays)
  }

  private func makeContext(
    batchSize: Int? = nil,
    authentication: CredentialAuthentication = CredentialAuthentication(accessToken: "accessToken"))
    -> CredentialGeneratorContext
  {
    let batchData = batchSize.map(BatchData.init)

    return CredentialGeneratorContext(
      credentialId: Self.credentialGeneratorContextMock.credentialId,
      issuerUrl: Self.credentialGeneratorContextMock.issuerUrl,
      credentialConfigurationId: Self.credentialGeneratorContextMock.credentialConfigurationId,
      batchData: batchData,
      authentication: authentication,
      issuerDisplays: Self.credentialGeneratorContextMock.issuerDisplays,
      medias: [])
  }
}
