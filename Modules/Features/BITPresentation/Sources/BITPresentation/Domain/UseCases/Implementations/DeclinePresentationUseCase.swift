import BITActivity
import BITNetworking
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - DeclinePresentationUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol DeclinePresentationUseCaseProtocol: Sendable {
  func callAsFunction(context: AuthorizationRequestContext) async throws -> PresentationResponse?
}

// MARK: - DeclinePresentationUseCase

struct DeclinePresentationUseCase: DeclinePresentationUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(context: AuthorizationRequestContext) async throws -> PresentationResponse? {
    switch context.transport {
    case .proximity:
      proximityRepository.decline()
      recordActivity(context: context)
      return nil
    case .network:
      guard let responseUri = context.authorizationRequest.responseUri else {
        return nil
      }
      do {
        let presentationResponse = try await authorizationRequestService.decline(url: responseUri, state: context.authorizationRequest.state, with: .accessDenied)
        recordActivity(context: context)
        return presentationResponse
      } catch {
        if shouldRecordPresentationActivity(after: error) {
          recordActivity(context: context)
        }

        throw error
      }
    }
  }

  // MARK: Private

  @Injected(\.authorizationRequestService) private var authorizationRequestService
  @Injected(\.activityService) private var activityService
  @Injected(\.proximityPresentationRepository) private var proximityRepository

  private func shouldRecordPresentationActivity(after error: Error) -> Bool {
    if error is PresentationResponseValidationError {
      return true
    }

    guard let networkError = error as? NetworkError else {
      return false
    }

    switch networkError.status {
    case .hostnameNotFound,
         .noConnection,
         .timeout,
         .unknown:
      return false
    default:
      return true
    }
  }

  private func recordActivity(context: AuthorizationRequestContext) {
    guard let credential = context.selectedCredential else { return }

    let activity = Activity(context: context, credential: credential, type: .presentationDeclined)
    _ = try? activityService.create(activity, credentialId: credential.id)
  }
}
