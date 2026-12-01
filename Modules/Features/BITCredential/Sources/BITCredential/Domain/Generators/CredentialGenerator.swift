import BITAnyCredentialFormat
import BITCredentialShared
import BITOca
import BITOpenID
import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - CredentialGeneratorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol CredentialGeneratorProtocol: Sendable {
  func generate(
    for credentialsWithKeyBinding: [CredentialWithKeyBinding],
    rawOcaBundle: RawOcaBundle?,
    rawVcSchema: VcSchema?,
    metadataWrapper: CredentialIssuerMetadataWrapper,
    authentication: CredentialAuthentication) async throws
    -> VerifiableCredential
  func generateDeferred(
    _ deferredCredentialContext: DeferredCredentialContext,
    keyBindings: [KeyBinding],
    rawOcaBundle: RawOcaBundle?,
    rawVcSchema: VcSchema?,
    metadataWrapper: CredentialIssuerMetadataWrapper,
    authentication: CredentialAuthentication) async throws
    -> DeferredCredential
}

// MARK: - CredentialGenerator

struct CredentialGenerator: CredentialGeneratorProtocol {

  // MARK: Internal

  func generate(
    for credentialsWithKeyBinding: [CredentialWithKeyBinding],
    rawOcaBundle: RawOcaBundle?,
    rawVcSchema: VcSchema?,
    metadataWrapper: CredentialIssuerMetadataWrapper,
    authentication: CredentialAuthentication) async throws
    -> VerifiableCredential
  {
    let (context, ocaBundle) = try await generateContext(
      rawOcaBundle: rawOcaBundle,
      rawVcSchema: rawVcSchema,
      metadataWrapper: metadataWrapper,
      authentication: authentication)

    if let ocaBundle {
      return try ocaCredentialGenerator.generate(for: credentialsWithKeyBinding, ocaBundle: ocaBundle, context: context)
    }
    return try metadataCredentialGenerator.generate(for: credentialsWithKeyBinding, selectedCredential: metadataWrapper.selectedCredential, context: context)
  }

  func generateDeferred(
    _ deferredCredentialContext: DeferredCredentialContext,
    keyBindings: [KeyBinding],
    rawOcaBundle: RawOcaBundle?,
    rawVcSchema: VcSchema?,
    metadataWrapper: CredentialIssuerMetadataWrapper,
    authentication: CredentialAuthentication) async throws
    -> DeferredCredential
  {
    let (context, ocaBundle) = try await generateContext(
      rawOcaBundle: rawOcaBundle,
      rawVcSchema: rawVcSchema,
      metadataWrapper: metadataWrapper,
      authentication: authentication)

    return if let ocaBundle {
      try ocaCredentialGenerator.generateDeferred(
        deferredCredentialContext,
        keyBindings: keyBindings,
        ocaBundle: ocaBundle,
        context: context)
    } else {
      try metadataCredentialGenerator.generateDeferred(
        deferredCredentialContext,
        keyBindings: keyBindings,
        selectedCredential: metadataWrapper.selectedCredential,
        context: context)
    }
  }

  // MARK: Private

  @Injected(\.ocaBundler) private var ocaBundler
  @Injected(\.ocaCredentialGenerator) private var ocaCredentialGenerator
  @Injected(\.metadataCredentialGenerator) private var metadataCredentialGenerator

  private func generateContext(
    rawOcaBundle: RawOcaBundle?,
    rawVcSchema: VcSchema?,
    metadataWrapper: CredentialIssuerMetadataWrapper,
    authentication: CredentialAuthentication) async throws
    -> (CredentialGeneratorContext, OcaBundle?)
  {
    let id = UUID()
    let issuerDisplays = try createIssuerDisplays(from: metadataWrapper.credentialIssuerMetadata)
    let ocaBundle = rawOcaBundle.flatMap { try? ocaBundler.createOcaBundle($0) }
    let rawCredentialData = RawCredentialData(
      rawOIDMetadata: metadataWrapper.rawData,
      rawOcaBundle: rawOcaBundle,
      rawVcSchema: rawVcSchema)
    let batchData = createBatchData(batchSize: metadataWrapper.credentialIssuerMetadata.batchCredentialIssuance?.batchSize)

    return (
      CredentialGeneratorContext(
        credentialId: id,
        issuerUrl: metadataWrapper.credentialIssuerMetadata.credentialIssuer,
        credentialConfigurationId: metadataWrapper.credentialConfigurationId,
        batchData: batchData,
        authentication: authentication,
        issuerDisplays: issuerDisplays,
        rawCredentialData: rawCredentialData),
      ocaBundle)
  }

  private func createBatchData(batchSize: Int?) -> BatchData? {
    guard let batchSize else {
      return nil
    }

    return BatchData(batchSize: batchSize)
  }

  private func createIssuerDisplays(from issuerMetadata: CredentialIssuerMetadata) throws -> [CredentialIssuerDisplay] {
    guard let trustStatement = issuerMetadata.identityTrustStatement else {
      throw GovernanceError.unverifiedActor
    }
    let issuerNames = trustStatement.payload.entityNames.getAllDisplays()
    let metadataDisplays = issuerMetadata.display ?? []
    return issuerNames.keys
      .sorted()
      .map { locale in
        CredentialIssuerDisplay(
          locale: locale,
          name: issuerNames[locale],
          image: displayImage(for: locale, in: metadataDisplays))
      }
  }

  private func displayImage(for locale: String, in displays: [CredentialIssuerMetadata.Display]) -> Data? {
    if let exactMatch = displays.first(where: { $0.locale == locale }) {
      return exactMatch.logo?.url?.dataURLData
    }

    let prefixMatch = displays.first { display in
      guard let displayLocale = display.locale else { return false }
      // we cannot know if the entity name locale or metadata locale is more precise
      return displayLocale.hasPrefix(locale) || locale.hasPrefix(displayLocale)
    }
    return prefixMatch?.logo?.url?.dataURLData
  }
}
