import BITAnalytics
import BITCredential
import BITCredentialShared
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - GetCompatibleCredentialsUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetCompatibleCredentialsUseCaseProtocol: Sendable {
  func callAsFunction(using query: DcqlQuery) async throws -> [CompatibleCredential]
}

// MARK: - GetCompatibleCredentialsUseCase

struct GetCompatibleCredentialsUseCase: GetCompatibleCredentialsUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(using query: DcqlQuery) async throws -> [CompatibleCredential] {
    let credentials = try await credentialRepository.getAllAcceptedVerifiableCredentials().filter(isPresentable)
    guard !credentials.isEmpty else {
      return []
    }

    let candidates = try await dcqlCredentialMatcher.match(credentials: credentials, with: query.query).map(\.credential)
    let checkedCredentials = await checkStatuses(of: candidates).filter(isPresentable)
    guard !checkedCredentials.isEmpty else {
      return []
    }

    var compatibleCredentials = [CompatibleCredential]()
    for match in try await dcqlCredentialMatcher.match(credentials: checkedCredentials, with: query.query) {
      do {
        try await compatibleCredentials.append(match.rendered(as: credentialRenderer.renderWithClaims(match.credential, decoding: match.presentedItem)))
      } catch {
        analytics.log(errorEvent: AnalyticsErrorEvent.claimsRenderingFailed(error: error))
      }
    }
    return compatibleCredentials.sortedByDisplayOrder(using: \.credential)
  }

  // MARK: Private

  @Injected(\.analytics) private var analytics: AnalyticsProtocol
  @Injected(\.credentialRepository) private var credentialRepository
  @Injected(\.dcqlCredentialMatcher) private var dcqlCredentialMatcher
  @Injected(\.credentialRenderer) private var credentialRenderer
  @Injected(\.checkAndUpdateCredentialStatusUseCase) private var checkAndUpdateCredentialStatusUseCase

  private func checkStatuses(of credentials: [VerifiableCredential]) async -> [VerifiableCredential] {
    var matchedIds = Set<UUID>()
    let uniqueCredentials = credentials.filter { matchedIds.insert($0.id).inserted }
    guard !uniqueCredentials.isEmpty else { return [] }

    return (try? await checkAndUpdateCredentialStatusUseCase(uniqueCredentials)) ?? uniqueCredentials
  }

  private func isPresentable(_ credential: VerifiableCredential) -> Bool {
    switch credential.presentableBundleItem?.status {
    case .businessExpired,
         .suspended,
         .unknown,
         .unsupported,
         .valid:
      true
    case .expired,
         nil,
         .notYetValid,
         .revoked:
      false
    }
  }

}

// MARK: GetCompatibleCredentialsUseCase.AnalyticsErrorEvent

extension GetCompatibleCredentialsUseCase {
  enum AnalyticsErrorEvent: AnalyticsErrorEventProtocol {
    func error() -> any Error {
      switch self {
      case .claimsRenderingFailed(let error):
        error
      }
    }

    case claimsRenderingFailed(error: Error)
  }
}
