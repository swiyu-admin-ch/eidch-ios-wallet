import BITActivity
import BITCredential
import BITNetworking
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - DeclinePresentationUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol DeclinePresentationUseCaseProtocol: Sendable {
  func callAsFunction(context: AuthorizationRequestContext, recordDeclinedActivity: Bool) async throws -> PresentationResponse?
}

extension DeclinePresentationUseCaseProtocol {
  func callAsFunction(context: AuthorizationRequestContext) async throws -> PresentationResponse? {
    try await callAsFunction(context: context, recordDeclinedActivity: true)
  }
}

// MARK: - DeclinePresentationUseCase

struct DeclinePresentationUseCase: DeclinePresentationUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(context: AuthorizationRequestContext, recordDeclinedActivity: Bool) async throws -> PresentationResponse? {
    switch context.transport {
    case .proximity:
      proximityRepository.decline()
      await recordDecline(context: context, when: recordDeclinedActivity)
      return nil
    case .network:
      guard let responseUri = context.authorizationRequest.responseUri else {
        return nil
      }
      do {
        let presentationResponse = try await authorizationRequestService.decline(url: responseUri, state: context.authorizationRequest.state, with: .accessDenied)
        await recordDecline(context: context, when: recordDeclinedActivity)
        return presentationResponse
      } catch {
        if hasReachedVerifier(after: error) {
          await recordDecline(context: context, when: recordDeclinedActivity)
        }

        throw error
      }
    }
  }

  // MARK: Private

  @Injected(\.authorizationRequestService) private var authorizationRequestService
  @Injected(\.presentationRepository) private var presentationRepository
  @Injected(\.activityRepository) private var activityRepository
  @Injected(\.proximityPresentationRepository) private var proximityRepository

  private var isActivityHistoryEnabled: Bool {
    (try? activityRepository.isActivityHistoryEnabled()) ?? false
  }

  private func hasReachedVerifier(after error: Error) -> Bool {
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

  private func recordDecline(context: AuthorizationRequestContext, when shouldRecord: Bool) async {
    guard shouldRecord, isActivityHistoryEnabled, let presentedItem = context.selectedCredential?.presentedItem else { return }

    try? await presentationRepository.recordDecline(PresentationRecord(context: context, presentedItem: presentedItem))
  }
}
