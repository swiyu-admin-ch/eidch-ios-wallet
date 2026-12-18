import Foundation

// MARK: - CredentialMedia

public struct CredentialMedia: Codable, Equatable, Hashable, Sendable {

  // MARK: Lifecycle

  public init(kind: Kind, mimeType: String?, data: Data) {
    self.kind = kind
    self.mimeType = mimeType
    self.data = data
  }

  // MARK: Public

  public enum Kind: String, Codable, CaseIterable, Sendable {
    case issuerMetadata
    case ocaBundle
    case identityTrustStatement
    case jsonSchema
    case credentialJson
  }

  public let kind: Kind
  public let mimeType: String?
  public let data: Data
}
