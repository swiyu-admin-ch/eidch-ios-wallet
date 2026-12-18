import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnyCredentialFormat
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITOpenID
@testable import BITTestingCore

// swiftlint:disable force_unwrapping

// MARK: - MetadataCredentialGeneratorTests

@Suite(.container)
struct MetadataCredentialGeneratorTests {

  // MARK: Lifecycle

  init() {
    let metadataRendererSpy = MetadataRendererProtocolSpy()
    metadataRendererSpy.displaysForReturnValue = Self.displays
    metadataRendererSpy.clustersForConfigurationReturnValue = [Self.cluster]
    Container.shared.metadataRenderer.register { metadataRendererSpy }

    self.metadataRendererSpy = metadataRendererSpy
    anyCredentialSpy = Self.makeAnyCredential()
    credentialWithoutKeyBinding = CredentialWithKeyBinding(credential: anyCredentialSpy, keyBinding: nil)
    generator = MetadataCredentialGenerator()
  }

  // MARK: Internal

  // MARK: - Generate Verifiable credential

  @Test(arguments: [true, false])
  func generate_returnsCredentialWithTheKeyBindingItWasGivenIfAny(hasKeyBinding: Bool) throws {
    let credentials = hasKeyBinding
      ? [CredentialWithKeyBinding(credential: anyCredentialSpy, keyBinding: Self.credentialKeyBinding)]
      : [credentialWithoutKeyBinding]

    let credential = try generator.generate(
      for: credentials,
      selectedCredential: selectedCredentialMock,
      context: Self.credentialGeneratorContextMock)

    assertCredential(credential, selectedKeyBinding: hasKeyBinding ? Self.credentialKeyBinding : nil, rawPayload: anyCredentialSpy.raw)
  }

  @Test
  func generate_rendersPrimaryCredentialWithSelectedConfiguration() throws {
    let credential = try generator.generate(
      for: [credentialWithoutKeyBinding],
      selectedCredential: selectedCredentialMock,
      context: Self.credentialGeneratorContextMock)

    #expect(credential.displays == Self.displays)
    #expect(credential.clusters == [Self.cluster])
    #expect(metadataRendererSpy.clustersForConfigurationCallsCount == 1)
    let receivedClaims = metadataRendererSpy.clustersForConfigurationReceivedArguments?.claims
    #expect(receivedClaims.map { NSDictionary(dictionary: $0) } == NSDictionary(dictionary: Self.claimsMock))
    #expect(anyCredentialSpy.getClaimsJSONReceivedClaimSet == .nonTechnical)
  }

  @Test
  func generate_clustersFail_throws() {
    metadataRendererSpy.clustersForConfigurationThrowableError = TestingError.error

    #expect(throws: TestingError.error) {
      try generator.generate(
        for: [credentialWithoutKeyBinding],
        selectedCredential: selectedCredentialMock,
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
      selectedCredential: selectedCredentialMock,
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
      for: [credentialWithoutKeyBinding],
      selectedCredential: selectedCredentialMock,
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
        selectedCredential: selectedCredentialMock,
        context: context).authentication
    } else {
      try generator.generate(
        for: [credentialWithoutKeyBinding],
        selectedCredential: selectedCredentialMock,
        context: context).authentication
    }

    #expect(authentication == Self.authenticationMock)
  }

  @Test
  func generateDeferredCredential_returnsDeferredCredential() throws {
    let deferredCredential = try generator.generateDeferred(
      Self.deferredCredentialContextMock,
      keyBindings: Self.credentialKeyBindings,
      selectedCredential: selectedCredentialMock,
      context: Self.credentialGeneratorContextMock)

    assertDeferredCredential(
      deferredCredential,
      context: Self.credentialGeneratorContextMock,
      keyBindings: Self.credentialKeyBindings,
      deferredCredentialContext: Self.deferredCredentialContextMock)
  }

  // MARK: Private

  private static let credentialNameMock = "credentialName"

  private static let displays = [CredentialDisplay(name: "metadata", locale: "de-CH", summary: "metadata summary")]
  private static let cluster = CredentialClaimCluster(claims: [CredentialClaim(path: [.string("firstName")], value: "Ada")])

  private static let formatMock = CredentialFormat.vcSdJwt
  private static let issuerMock = "issuer"
  private static let validFromMock = Date()
  private static let validUntilMock = Date()
  private static let rawPayloadMock1 = "rawPayloadMock1"
  private static let rawPayloadMock2 = "rawPayloadMock2"
  private static let authenticationMock = CredentialAuthentication(accessToken: "access-token", refreshToken: "refresh-token")
  private static let deferredCredentialContextMock = DeferredCredentialContext.Mock.sample
  private static let credentialGeneratorContextMock = CredentialGeneratorContext.Mock.sample
  private static let credentialKeyBinding = KeyBinding(id: UUID(), algorithm: "ES512", bindingType: .hardware)
  private static let credentialKeyBindings = [credentialKeyBinding]

  private static var claimsMock: JSON {
    ["given_name": "Ada"]
  }

  private let anyCredentialSpy: AnyCredentialSpy
  private let credentialWithoutKeyBinding: CredentialWithKeyBinding
  private let metadataRendererSpy: MetadataRendererProtocolSpy
  private let generator: MetadataCredentialGenerator

  private var selectedCredentialMock: any CredentialIssuerMetadata.AnyCredentialConfigurationSupported {
    CredentialIssuerMetadata.Mock.credentialComplex.credentialConfigurationsSupported[Self.credentialNameMock]!
  }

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

// swiftlint:enable force_unwrapping
