import BITCredential
import BITCredentialShared
import BITOpenID
import FactoryKit
import Spyable

// MARK: - GetCompatibleCredentialsUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetCompatibleCredentialsUseCaseProtocol: Sendable {
  func callAsFunction(using authorizationRequest: AuthorizationRequest) async throws -> [CompatibleCredential]
}

// MARK: - GetCompatibleCredentialsUseCase

struct GetCompatibleCredentialsUseCase: GetCompatibleCredentialsUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(using authorizationRequest: AuthorizationRequest) async throws -> [CompatibleCredential] {
    let allAcceptedCredentials = try await credentialRepository.getAllAcceptedVerifiableCredentials()
    let credentials = filterStatus(of: allAcceptedCredentials)
    guard !credentials.isEmpty else {
      return []
    }

    let compatibleCredentials = try await dcqlCredentialMatcher
      .match(credentials: credentials, with: authorizationRequest.dcqlQuery)
      .sortedByDisplayOrder(using: \.credential)

    guard !compatibleCredentials.isEmpty else {
      return []
    }

    return compatibleCredentials
  }

  // MARK: Private

  @Injected(\.credentialRepository) private var credentialRepository
  @Injected(\.dcqlCredentialMatcher) private var dcqlCredentialMatcher
  @Injected(\.selectCredentialBundleItemUseCase) private var selectCredentialBundleItemUseCase: SelectCredentialBundleItemUseCaseProtocol

  private func filterStatus(of credentials: [VerifiableCredential]) -> [VerifiableCredential] {
    credentials.filter { credential in
      do {
        let selectedBundleItem = try selectCredentialBundleItemUseCase(credential)
        switch selectedBundleItem.status {
        case .businessExpired,
             .suspended,
             .unknown,
             .unsupported,
             .valid:
          return true
        case .expired,
             .notYetValid,
             .revoked:
          return false
        }
      } catch {
        return false
      }
    }
  }

}
