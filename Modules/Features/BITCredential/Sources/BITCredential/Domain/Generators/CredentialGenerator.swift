import BITAnyCredentialFormat
import BITCore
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

    var credential = if let ocaBundle {
      try ocaCredentialGenerator.generate(for: credentialsWithKeyBinding, ocaBundle: ocaBundle, context: context)
    } else {
      try metadataCredentialGenerator.generate(for: credentialsWithKeyBinding, selectedCredential: metadataWrapper.selectedCredential, context: context)
    }

    let credentialJson = try credentialsWithKeyBinding.first.map { try CredentialMedia.credentialJsonMedia(for: $0.credential) }
    credential.media = context.medias + [credentialJson].compactMap { $0 }
    return credential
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

    var credential = if let ocaBundle {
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

    credential.issuerDid = metadataWrapper.metadataJws.header.keyIdentifier?
      .split(separator: "#", maxSplits: 1)
      .first
      .map(String.init)
    credential.media = context.medias
    return credential
  }

  // MARK: Private

  @Injected(\.ocaBundler) private var ocaBundler
  @Injected(\.ocaCredentialGenerator) private var ocaCredentialGenerator
  @Injected(\.metadataCredentialGenerator) private var metadataCredentialGenerator
  @Injected(\.issuerDisplayGenerator) private var issuerDisplayGenerator

  private func generateContext(
    rawOcaBundle: RawOcaBundle?,
    rawVcSchema: VcSchema?,
    metadataWrapper: CredentialIssuerMetadataWrapper,
    authentication: CredentialAuthentication) async throws
    -> (CredentialGeneratorContext, OcaBundle?)
  {
    let id = UUID()
    let identityTrustStatement = try identityTrustStatement(of: metadataWrapper.credentialIssuerMetadata)
    let issuerDisplays = issuerDisplayGenerator(
      metadataDisplays: metadataWrapper.credentialIssuerMetadata.display,
      entityNames: identityTrustStatement.payload.entityNames.getAllDisplays())
    let ocaBundle = rawOcaBundle.flatMap { try? ocaBundler.createOcaBundle($0) }
    let batchData = createBatchData(batchSize: metadataWrapper.credentialIssuerMetadata.batchCredentialIssuance?.batchSize)

    return (
      CredentialGeneratorContext(
        credentialId: id,
        issuerUrl: metadataWrapper.credentialIssuerMetadata.credentialIssuer,
        credentialConfigurationId: metadataWrapper.credentialConfigurationId,
        batchData: batchData,
        authentication: authentication,
        issuerDisplays: issuerDisplays,
        medias: createMedias(
          metadataWrapper: metadataWrapper,
          rawOcaBundle: rawOcaBundle,
          rawVcSchema: rawVcSchema,
          identityTrustStatement: CredentialMedia.identityTrustStatementMedia(identityTrustStatement))),
      ocaBundle)
  }

  private func createMedias(
    metadataWrapper: CredentialIssuerMetadataWrapper,
    rawOcaBundle: RawOcaBundle?,
    rawVcSchema: VcSchema?,
    identityTrustStatement: CredentialMedia?)
    -> [CredentialMedia]
  {
    let issuerMetadata = CredentialMedia(
      kind: .issuerMetadata,
      mimeType: MimeType.jwt.rawValue,
      data: Data(metadataWrapper.metadataJws.rawJWS.utf8))
    let ocaBundle = rawOcaBundle.map { CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: $0) }
    let vcSchema = rawVcSchema.map { CredentialMedia(kind: .jsonSchema, mimeType: MimeType.json.rawValue, data: $0) }

    return [issuerMetadata, ocaBundle, vcSchema, identityTrustStatement].compactMap { $0 }
  }

  private func createBatchData(batchSize: Int?) -> BatchData? {
    guard let batchSize else {
      return nil
    }

    return BatchData(batchSize: batchSize)
  }

  private func identityTrustStatement(of issuerMetadata: CredentialIssuerMetadata) throws -> IdentityTrustStatement {
    guard let trustStatement = issuerMetadata.identityTrustStatement else {
      throw GovernanceError.unverifiedActor
    }
    return trustStatement
  }

}
