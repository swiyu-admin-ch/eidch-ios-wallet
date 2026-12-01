import BITCredentialShared
import BITOpenID
import FactoryKit
import Spyable

// MARK: - IsCredentialRefreshableUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol IsCredentialRefreshableUseCaseProtocol: Sendable {
  func callAsFunction(_ credential: VerifiableCredential) async throws -> Bool
}

// MARK: - IsCredentialRefreshableUseCase

struct IsCredentialRefreshableUseCase: IsCredentialRefreshableUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(_ credential: VerifiableCredential) async throws -> Bool {
    if credential.authentication.refreshToken == nil {
      return false
    }

    let metadataJws = try await fetchMetadataUseCase(for: credential.issuerUrl)

    guard
      let selectedConfigurationId = credential.selectedConfigurationId,
      let metadataWrapper = try? CredentialIssuerMetadataWrapper(credentialConfigurationId: selectedConfigurationId, metadataJws: metadataJws)
    else {
      return true
    }

    return !metadataWrapper.selectedCredential.credentialRefreshDisabled
  }

  // MARK: Private

  @Injected(\.fetchMetadataUseCase) private var fetchMetadataUseCase: FetchMetadataUseCaseProtocol
}
