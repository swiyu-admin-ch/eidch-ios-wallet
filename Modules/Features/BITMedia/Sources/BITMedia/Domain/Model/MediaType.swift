import BITEntities

// MARK: - MediaType

public enum MediaType: String, CaseIterable, Sendable {
  case ocaBundle
  case issuerMetadata
  case jsonSchema
  case nonComplianceTrustListStatement
  case authorizationRequest = "requestObject"
  case identityTrustStatement
  case credentialJson
  case image
}

extension MediaType {

  // MARK: Lifecycle

  init(_ entityType: MediaEntity.MediaType) {
    switch entityType {
    case .ocaBundle: self = .ocaBundle
    case .issuerMetadata: self = .issuerMetadata
    case .jsonSchema: self = .jsonSchema
    case .nonComplianceTrustListStatement: self = .nonComplianceTrustListStatement
    case .authorizationRequest: self = .authorizationRequest
    case .identityTrustStatement: self = .identityTrustStatement
    case .credentialJson: self = .credentialJson
    case .image: self = .image
    }
  }

  // MARK: Internal

  var entityType: MediaEntity.MediaType {
    switch self {
    case .ocaBundle: .ocaBundle
    case .issuerMetadata: .issuerMetadata
    case .jsonSchema: .jsonSchema
    case .nonComplianceTrustListStatement: .nonComplianceTrustListStatement
    case .authorizationRequest: .authorizationRequest
    case .identityTrustStatement: .identityTrustStatement
    case .credentialJson: .credentialJson
    case .image: .image
    }
  }
}

// MARK: CustomStringConvertible

extension MediaType: CustomStringConvertible {

  public var description: String {
    rawValue
  }

}
