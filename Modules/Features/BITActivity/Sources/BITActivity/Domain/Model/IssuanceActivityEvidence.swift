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

  init(_ record: IssuanceActivityRecord) {
    self.init(
      issuerDid: record.issuerDid,
      issuerUrl: record.issuerUrl,
      createdAt: record.createdAt,
      signedMetadataJwt: record.signedMetadataJwt,
      ocaBundle: record.ocaBundle,
      issuedCredential: record.displayedItemPayload.flatMap { String(data: $0, encoding: .utf8) })
  }

  // MARK: Public

  public let issuerDid: String
  public let issuerUrl: String?
  public let createdAt: Date
  public let signedMetadataJwt: String?
  public let ocaBundle: String?
  public let issuedCredential: String?
}
