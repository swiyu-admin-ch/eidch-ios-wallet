import BITActivity
import BITAnyCredentialFormat
import BITCore
import BITCredential
import BITCredentialShared
import BITCrypto
import BITLocalAuthentication
import BITNetworking
import BITOpenID
import BITVault
import FactoryKit
import Foundation

// MARK: - SubmitPresentationUseCaseError

enum SubmitPresentationUseCaseError: String, AppError {
  case missingSelectedCredential = "SP000"
  case missingPresentedItem = "SP001"
  case missingResponseUri = "SP300"

  var failureReason: String? {
    switch self {
    case .missingSelectedCredential: "No selected credential found during presentation submission"
    case .missingPresentedItem: "Selected credential has no presented bundle item during presentation submission"
    case .missingResponseUri: "Presentation authorization request has no response URI"
    }
  }
}

// MARK: - SubmitPresentationUseCase

public struct SubmitPresentationUseCase: SubmitPresentationUseCaseProtocol {

  // MARK: Public

  /// `important`: The implementation supports and takes only the first input descriptor give by the context
  ///
  /// The supports of multiple input descriptor has to be defined.
  public func execute(context: AuthorizationRequestContext) -> AsyncThrowingStream<SubmitPresentationEvent, Error> {
    AsyncThrowingStream(SubmitPresentationEvent.self) { continuation in
      let task = Task {
        do {
          #warning("The submit should take in consideration multiple input descriptors in the future. For now it only takes the first one given by the context.")

          guard let selectedCredential = context.selectedCredential else {
            throw SubmitPresentationUseCaseError.missingSelectedCredential
          }

          guard let presentedItem = selectedCredential.presentedItem else {
            throw SubmitPresentationUseCaseError.missingPresentedItem
          }

          let authorizationResponse = try await authorizationResponseBodyGenerator(for: selectedCredential, authorizationRequest: context.authorizationRequest, withOrigin: context.origin)

          let target = try target(for: context)

          let presentation = PresentationRecord(context: context, presentedItem: presentedItem)
          try await presentationRepository.countPresentation(of: presentation.batchItemIds)
          let recordsActivity = isActivityHistoryEnabled
          if recordsActivity {
            try await presentationRepository.recordAcceptance(presentation)
          }

          do {
            try await submit(to: target, authorizationResponse: authorizationResponse, continuation: continuation)
          } catch {
            if recordsActivity, !hasReachedVerifier(after: error) {
              try? await presentationRepository.delete(presentation.id)
            }
            throw error
          }
        } catch {
          continuation.finish(throwing: error)
        }
      }

      continuation.onTermination = { _ in task.cancel() }
    }
  }

  // MARK: Private

  private enum Target {
    case proximity
    case network(responseUri: URL, encryption: AuthorizationResponseEncryption)
  }

  @Injected(\.proximityPresentationRepository) private var proximityRepository: ProximityPresentationRepositoryProtocol
  @Injected(\.openID4VPRepository) private var repository
  @Injected(\.authorizationResponseBodyGenerator) private var authorizationResponseBodyGenerator
  @Injected(\.authorizationResponseEncryptionGenerator) private var authorizationResponseEncryptionGenerator
  @Injected(\.presentationRepository) private var presentationRepository
  @Injected(\.activityRepository) private var activityRepository

  private var isActivityHistoryEnabled: Bool {
    (try? activityRepository.isActivityHistoryEnabled()) ?? false
  }

  private func target(for context: AuthorizationRequestContext) throws -> Target {
    switch context.transport {
    case .proximity:
      return .proximity
    case .network:
      guard let responseUri = context.authorizationRequest.responseUri else {
        throw SubmitPresentationUseCaseError.missingResponseUri
      }
      return try .network(
        responseUri: responseUri,
        encryption: authorizationResponseEncryptionGenerator(for: context.authorizationRequest.clientMetadata))
    }
  }

  private func submit(
    to target: Target,
    authorizationResponse: AuthorizationResponse,
    continuation: AsyncThrowingStream<SubmitPresentationEvent, Error>.Continuation) async throws
  {
    switch target {
    case .proximity:
      try await submitOverProximity(
        authorizationResponse: authorizationResponse,
        continuation: continuation)
    case .network(let responseUri, let encryption):
      let presentationResponse = try await repository.submit(authorizationResponse: authorizationResponse, to: responseUri, encryption: encryption)
      continuation.yield(.success(presentationResponse))
      continuation.finish()
    }
  }

  private func submitOverProximity(
    authorizationResponse: AuthorizationResponse,
    continuation: AsyncThrowingStream<SubmitPresentationEvent, Error>.Continuation) async throws
  {
    for try await proximityEvent in proximityRepository.submit(authorizationResponse: authorizationResponse) {
      switch proximityEvent {
      case .progress(let progress):
        continuation.yield(.progress(progress))
      case .success:
        continuation.yield(.success(nil))
        continuation.finish()
        return
      }
    }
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
}
