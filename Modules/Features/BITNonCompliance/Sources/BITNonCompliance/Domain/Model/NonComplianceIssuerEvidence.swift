import BITActivity
import BITCore
import BITCredentialShared
import Foundation

// MARK: - NonComplianceIssuerEvidence

public struct NonComplianceIssuerEvidence: Hashable, Sendable {

  // MARK: Lifecycle

  public init(
    issuerDid: String?,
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

  init(_ evidence: IssuanceActivityEvidence) {
    self.init(
      issuerDid: evidence.issuerDid,
      issuerUrl: evidence.issuerUrl,
      createdAt: evidence.createdAt,
      signedMetadataJwt: evidence.signedMetadataJwt,
      ocaBundle: evidence.ocaBundle,
      issuedCredential: evidence.issuedCredential)
  }

  // MARK: Internal

  let issuerDid: String?
  let issuerUrl: String?
  let createdAt: Date
  /// Absent for credentials issued before the wallet started retaining it.
  let signedMetadataJwt: String?
  let ocaBundle: String?
  /// Only transmitted for reports about illegal content or purpose.
  let issuedCredential: String?
}

extension NonComplianceIssuerEvidence {

  // MARK: Lifecycle

  public init(credential: VerifiableCredential) {
    self.init(
      issuerDid: credential.issuer,
      issuerUrl: credential.issuerUrl.absoluteString,
      createdAt: credential.createdAt,
      signedMetadataJwt: Self.signedMetadataJwt(in: credential.media),
      ocaBundle: Self.utf8String(credential.media.first { $0.kind == .ocaBundle }?.data),
      issuedCredential: Self.utf8String(credential.bundleItems.first?.payload))
  }

  // MARK: Private

  private static func utf8String(_ data: Data?) -> String? {
    data.flatMap { String(data: $0, encoding: .utf8) }
  }

  private static func signedMetadataJwt(in media: [CredentialMedia]) -> String? {
    guard let metadata = media.first(where: { $0.kind == .issuerMetadata }), metadata.mimeType == MimeType.jwt.rawValue else { return nil }
    return utf8String(metadata.data)
  }
}
