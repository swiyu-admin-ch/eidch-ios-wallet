import BITJWT
import BITNonCompliance
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - PrepareCredentialIssuanceUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol PrepareCredentialIssuanceUseCaseProtocol: Sendable {
  func callAsFunction(offer: CredentialOffer) async throws -> CredentialIssuanceContext
}

// MARK: - PrepareCredentialIssuanceUseCase

struct PrepareCredentialIssuanceUseCase: PrepareCredentialIssuanceUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(offer: CredentialOffer) async throws -> CredentialIssuanceContext {
    let metadataJws = try await fetchMetadataUseCase(for: offer.issuer)
    let metadataWrapper = try CredentialIssuerMetadataWrapper(offer: offer, metadataJws: metadataJws)
    let issuerDid = try didResolverHelper.getDid(from: metadataJws.header.keyIdentifier)
    let vcSchemaId = metadataWrapper.selectedCredential.vcSchemaId

    try await protectedIssuanceValidator(issuerDid: issuerDid, vcSchemaId: vcSchemaId, metadataWrapper: metadataWrapper)
    return CredentialIssuanceContext(offer: offer, metadataWrapper: metadataWrapper)
  }

  // MARK: Private

  @Injected(\.fetchMetadataUseCase) private var fetchMetadataUseCase
  @Injected(\.didResolverHelper) private var didResolverHelper
  @Injected(\.protectedIssuanceValidator) private var protectedIssuanceValidator
}
