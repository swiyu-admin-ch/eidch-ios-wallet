import BITCredentialShared
import BITEntities
import Foundation

public struct IssuanceActivityEvidence: Codable, Hashable, Sendable {

  // MARK: Lifecycle

  public init(
    issuerDid: String,
    issuerUrl: String?,
    createdAt: Date,
    signedMetadataJwt: String?,
    ocaBundle: String?,
    issuedCredential: String?)
  {
    self.issuerDid = issuerDid
    self.issuerUrl = issuerUrl
    self.createdAt = createdAt
    self.signedMetadataJwt = signedMetadataJwt
    self.ocaBundle = ocaBundle
    self.issuedCredential = issuedCredential
  }

  init(_ entity: CredentialActivityEntity) {
    let rawCredentialData = entity.rawCredentialData.map(RawCredentialData.init)
    self.init(
      issuerDid: entity.issuer,
      issuerUrl: entity.credential.first?.issuerUrl,
      createdAt: entity.createdAt,
      signedMetadataJwt: rawCredentialData?.rawOIDMetadata.flatMap(Self.utf8String),
      ocaBundle: rawCredentialData?.rawOcaBundle.flatMap(Self.utf8String),
      issuedCredential: entity.bundleItem?.payload.flatMap(Self.utf8String))
  }

  // MARK: Public

  public let issuerDid: String
  public let issuerUrl: String?
  public let createdAt: Date
  public let signedMetadataJwt: String?
  public let ocaBundle: String?
  public let issuedCredential: String?

  // MARK: Private

  private static func utf8String(_ data: Data) -> String? {
    String(data: data, encoding: .utf8)
  }
}
