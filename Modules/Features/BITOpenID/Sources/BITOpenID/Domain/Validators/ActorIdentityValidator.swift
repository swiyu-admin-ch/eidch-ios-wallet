import BITJWT
import FactoryKit
import Spyable

// MARK: - ActorIdentityValidatorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ActorIdentityValidatorProtocol: Sendable {
  func validate(_ metadataJws: JWS<CredentialIssuerMetadataJWT>) async throws
  func validate(_ identityTrustStatement: IdentityTrustStatement, for actorDid: String) async throws
  func validate(issuerDid: String, metadataJws: JWS<CredentialIssuerMetadataJWT>) throws
}

// MARK: - ActorIdentityValidator

struct ActorIdentityValidator: ActorIdentityValidatorProtocol {

  // MARK: Internal

  func validate(_ metadataJws: JWS<CredentialIssuerMetadataJWT>) async throws {
    let actorDid = try didResolverHelper.getDid(from: metadataJws.header.keyIdentifier)
    guard TrustEnvironment(did: actorDid) != .external else {
      throw GovernanceError.unknownRegistry
    }
    guard let identityTrustStatement = metadataJws.payload.credentialIssuerMetadata.identityTrustStatement else {
      throw GovernanceError.unverifiedActor
    }
    try await validate(identityTrustStatement, for: actorDid)
  }

  func validate(_ identityTrustStatement: IdentityTrustStatement, for actorDid: String) async throws {
    guard TrustEnvironment(did: actorDid) != .external else {
      throw GovernanceError.unknownRegistry
    }
    do {
      try await trustStatementValidator.validate(identityTrustStatement, for: actorDid)
    } catch TrustStatementValidatorError.validationFailed {
      throw GovernanceError.unverifiedActor
    }
  }

  func validate(issuerDid: String, metadataJws: JWS<CredentialIssuerMetadataJWT>) throws {
    let metadataDid = try didResolverHelper.getDid(from: metadataJws.header.keyIdentifier)
    guard issuerDid == metadataDid else {
      throw GovernanceError.unverifiedActor
    }
  }

  // MARK: Private

  @Injected(\.trustStatementValidator) private var trustStatementValidator
  @Injected(\.didResolverHelper) private var didResolverHelper
}
