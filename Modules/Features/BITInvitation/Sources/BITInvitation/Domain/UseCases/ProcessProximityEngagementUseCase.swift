import BITCore
import CoreBluetooth
import FactoryKit
import Foundation
import Spyable

// MARK: - ProcessProximityEngagementUseCaseProtocol

@Spyable
@MainActor
protocol ProcessProximityEngagementUseCaseProtocol {
  func callAsFunction(url: URL) async throws -> InvitationProcessingResult
}

// MARK: - ProcessProximityEngagementUseCase

@MainActor
struct ProcessProximityEngagementUseCase: ProcessProximityEngagementUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(url: URL) async throws -> InvitationProcessingResult {
    guard CBManager.authorization == .allowedAlways else {
      return .bluetoothPermissionRequired
    }

    for try await event in startProximityEngagementUseCase(qrCode: url.absoluteString) {
      if case .request(let context) = event {
        return .presentation(context)
      }
    }

    throw ProcessProximityEngagementUseCaseError.missingAuthorizationRequest
  }

  // MARK: Private

  @Injected(\.startProximityEngagementUseCase) private var startProximityEngagementUseCase: StartProximityEngagementUseCaseProtocol
}

// MARK: - ProcessProximityEngagementUseCaseError

enum ProcessProximityEngagementUseCaseError: String, AppError {
  case missingAuthorizationRequest = "PP400"

  var failureReason: String? {
    switch self {
    case .missingAuthorizationRequest: "Proximity engagement ended without an authorization request"
    }
  }
}
