import BITAnyCredentialFormat
import BITCore
import BITCredentialShared
import BITOca
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - CredentialRendererProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol CredentialRendererProtocol: Sendable {
  func render(_ credential: VerifiableCredential) async -> VerifiableCredential
  func render(_ credential: DeferredCredential) async -> DeferredCredential
  func renderWithClaims(_ credential: VerifiableCredential) async throws -> VerifiableCredential
  func renderWithClaims(_ credential: VerifiableCredential, decoding bundleItem: BundleItem?) async throws -> VerifiableCredential
  func issuerDisplays(of media: [CredentialMedia]) -> [CredentialIssuerDisplay]
}

extension CredentialRendererProtocol {

  // MARK: Public

  public func renderWithClaimsOrCard(_ credential: VerifiableCredential) async -> VerifiableCredential {
    if let rendered = try? await renderWithClaims(credential) {
      return rendered
    }
    return await render(credential)
  }

  // MARK: Internal

  func render(_ credential: any CredentialProtocol) async -> any CredentialProtocol {
    switch credential {
    case let verifiableCredential as VerifiableCredential: await render(verifiableCredential)
    case let deferredCredential as DeferredCredential: await render(deferredCredential)
    default: credential
    }
  }

}

// MARK: - CredentialRenderer

struct CredentialRenderer: CredentialRendererProtocol {

  // MARK: Internal

  func render(_ credential: VerifiableCredential) async -> VerifiableCredential {
    let (ocaBundle, metadata) = parse(credential.media)
    let needsVct = RenderingSource.needsVct(ocaBundle: ocaBundle, metadata: metadata, selectedConfigurationId: credential.selectedConfigurationId)
    let vctClaims = needsVct ? await readableClaimsJSON(of: credential) : nil
    let source = RenderingSource(
      ocaBundle: ocaBundle,
      metadata: metadata,
      selectedConfigurationId: credential.selectedConfigurationId,
      vct: vctClaims.flatMap(Self.vct(in:)))
    var displays = displays(from: source)

    if
      let source,
      displays.contains(where: { $0.summary?.contains(Self.templateOpening) == true }),
      let claims = needsVct ? vctClaims : await readableClaimsJSON(of: credential),
      let clusters = try? clusters(for: claims, format: credential.format, source: source)
    {
      displays = displays.map { $0.resolvePathTemplate(with: clusters) }
    }

    var rendered = credential
    rendered.displays = displays
    rendered.issuerDisplays = issuerDisplays(media: credential.media, metadata: metadata)
    return rendered
  }

  func render(_ credential: DeferredCredential) async -> DeferredCredential {
    let (ocaBundle, metadata) = parse(credential.media)
    var rendered = credential
    rendered.displays = displays(from: RenderingSource(
      ocaBundle: ocaBundle,
      metadata: metadata,
      selectedConfigurationId: credential.selectedConfigurationId))
    rendered.issuerDisplays = issuerDisplays(media: credential.media, metadata: metadata)
    return rendered
  }

  func renderWithClaims(_ credential: VerifiableCredential) async throws -> VerifiableCredential {
    try await renderWithClaims(credential, decoding: credential.displayBundleItem)
  }

  func renderWithClaims(_ credential: VerifiableCredential, decoding bundleItem: BundleItem?) async throws -> VerifiableCredential {
    let (ocaBundle, metadata) = parse(credential.media)
    let claims: JSON? = if ocaBundle != nil || metadata != nil {
      try await claimsJSON(of: credential, decoding: bundleItem)
    } else {
      nil
    }
    let source = RenderingSource(
      ocaBundle: ocaBundle,
      metadata: metadata,
      selectedConfigurationId: credential.selectedConfigurationId,
      vct: claims.flatMap(Self.vct(in:)))

    var rendered = credential
    rendered.issuerDisplays = issuerDisplays(media: credential.media, metadata: metadata)
    guard let source, let claims else {
      rendered.displays = displays(from: source)
      rendered.clusters = []
      return rendered
    }

    let clusters = try clusters(for: claims, format: credential.format, source: source)
    rendered.displays = displays(from: source).map { $0.resolvePathTemplate(with: clusters) }
    rendered.clusters = clusters
    return rendered
  }

  func issuerDisplays(of media: [CredentialMedia]) -> [CredentialIssuerDisplay] {
    issuerDisplays(media: media, metadata: media.first { $0.kind == .issuerMetadata }.flatMap(StoredIssuerMetadata.decode))
  }

  // MARK: Private

  private static let templateOpening = "{{"
  private static let vctClaim = "vct"

  @Injected(\.ocaBundler) private var ocaBundler
  @Injected(\.ocaRenderer) private var ocaRenderer
  @Injected(\.metadataRenderer) private var metadataRenderer
  @Injected(\.issuerDisplayGenerator) private var issuerDisplayGenerator
  @Injected(\.createAnyCredentialUseCase) private var createAnyCredentialUseCase

  private static func vct(in claims: JSON) -> String? {
    claims[vctClaim] as? String
  }

  private func parse(_ media: [CredentialMedia]) -> (ocaBundle: OcaBundle?, metadata: CredentialIssuerMetadata?) {
    (
      media.first { $0.kind == .ocaBundle }.flatMap { try? ocaBundler.createOcaBundle($0.data) },
      media.first { $0.kind == .issuerMetadata }.flatMap(StoredIssuerMetadata.decode))
  }

  private func claimsJSON(of credential: VerifiableCredential, decoding bundleItem: BundleItem?) async throws -> JSON? {
    if let credentialJson = credential.media.first(where: { $0.kind == .credentialJson }) {
      return try credentialJson.credentialJsonClaims()
    }
    guard let payload = bundleItem?.payload else { return nil }
    return try await createAnyCredentialUseCase.execute(from: payload, format: credential.format).getClaimsJSON(.all)
  }

  private func readableClaimsJSON(of credential: VerifiableCredential) async -> JSON? {
    try? await claimsJSON(of: credential, decoding: credential.displayBundleItem)
  }

  private func issuerDisplays(media: [CredentialMedia], metadata: CredentialIssuerMetadata?) -> [CredentialIssuerDisplay] {
    let entityNames = media.first { $0.kind == .identityTrustStatement }.flatMap { IssuerEntityNames.from(mimeType: $0.mimeType, data: $0.data) }
      ?? metadata.flatMap { IssuerEntityNames.from($0) }
    return issuerDisplayGenerator(metadataDisplays: metadata?.display, entityNames: entityNames)
  }

  private func displays(from source: RenderingSource?) -> [CredentialDisplay] {
    switch source {
    case .oca(let ocaBundle): ocaRenderer.displays(from: ocaBundle)
    case .metadata(let configuration): metadataRenderer.displays(for: configuration)
    case nil: []
    }
  }

  private func clusters(for claims: JSON, format: CredentialFormat, source: RenderingSource) throws -> [CredentialClaimCluster] {
    let displayedClaims = format.claims(.nonTechnical, in: claims)
    return switch source {
    case .oca(let ocaBundle): try ocaRenderer.clusters(for: displayedClaims, format: format, ocaBundle: ocaBundle)
    case .metadata(let configuration): try metadataRenderer.clusters(for: displayedClaims, configuration: configuration)
    }
  }

}
