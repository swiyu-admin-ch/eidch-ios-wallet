import BITEntities
import Foundation

extension MediaEntity.MediaType {
  public init(_ kind: CredentialMedia.Kind) {
    switch kind {
    case .issuerMetadata: self = .issuerMetadata
    case .ocaBundle: self = .ocaBundle
    case .identityTrustStatement: self = .identityTrustStatement
    case .jsonSchema: self = .jsonSchema
    case .credentialJson: self = .credentialJson
    }
  }
}

extension CredentialMedia {
  public init?(_ entity: MediaEntity) {
    guard let kind = Kind(entity.type) else { return nil }
    self.init(kind: kind, mimeType: entity.mimeType, data: entity.data)
  }
}

extension CredentialMedia.Kind {
  public init?(_ type: MediaEntity.MediaType) {
    switch type {
    case .issuerMetadata: self = .issuerMetadata
    case .ocaBundle: self = .ocaBundle
    case .identityTrustStatement: self = .identityTrustStatement
    case .jsonSchema: self = .jsonSchema
    case .credentialJson: self = .credentialJson
    case .authorizationRequest,
         .image,
         .nonComplianceTrustListStatement: return nil
    }
  }
}
