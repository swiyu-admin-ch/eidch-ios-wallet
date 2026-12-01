import BITJWT
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - FetchMetadataUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol FetchMetadataUseCaseProtocol: Sendable {
  func callAsFunction(for issuerURL: URL) async throws -> JWS<CredentialIssuerMetadataJWT>
}

// MARK: - FetchMetadataUseCase

struct FetchMetadataUseCase: FetchMetadataUseCaseProtocol {

  func callAsFunction(for issuerURL: URL) async throws -> JWS<CredentialIssuerMetadataJWT> {
    let metadataJws = try await openID4VCIRepository.fetchMetadata(from: issuerURL)

    try await actorIdentityValidator.validate(metadataJws)

    return metadataJws
  }

  @Injected(\.openID4VCIRepository) private var openID4VCIRepository: OpenID4VCIRepositoryProtocol
  @Injected(\.actorIdentityValidator) private var actorIdentityValidator: ActorIdentityValidatorProtocol
}
