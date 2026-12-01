import BITCore
import BITCredential
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - ProcessInvitationUseCaseProtocol

@Spyable
@MainActor
protocol ProcessInvitationUseCaseProtocol {
  func callAsFunction(url: URL) async throws -> InvitationProcessingResult
}

// MARK: - ProcessInvitationUseCase

@MainActor
struct ProcessInvitationUseCase: ProcessInvitationUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(url: URL) async throws -> InvitationProcessingResult {
    switch try parseInvitationUseCase(url: url) {
    case .credentialOffer(let offer):
      try await .credentialOffer(prepareCredentialIssuanceUseCase(offer: offer))
    case .presentation:
      try await .presentation(fetchAuthorizationRequestUseCase(url: url))
    case .proximityEngagement:
      try await processProximityEngagementUseCase(url: url)
    }
  }

  // MARK: Private

  @Injected(\.parseInvitationUseCase) private var parseInvitationUseCase
  @Injected(\.prepareCredentialIssuanceUseCase) private var prepareCredentialIssuanceUseCase
  @Injected(\.fetchAuthorizationRequestUseCase) private var fetchAuthorizationRequestUseCase
  @Injected(\.processProximityEngagementUseCase) private var processProximityEngagementUseCase
}

// MARK: - ProcessInvitationUseCaseError

enum ProcessInvitationUseCaseError: String, AppError {
  case invalidCredential = "PI000"
  case wrongScheme = "PI400"

  var failureReason: String? {
    switch self {
    case .invalidCredential: "Invitation returned neither a verifiable nor a deferred credential"
    case .wrongScheme: "Invitation URL scheme is not supported"
    }
  }
}
