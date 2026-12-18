import BITClaimsPathPointer
import BITCore
import BITCredentialShared
import Foundation

// MARK: - UnregisteredActivityService

struct UnregisteredActivityService: ActivityActorDisplayRendererProtocol, ActivityCredentialRendererProtocol, PresentedClaimsResolverProtocol, ActorComplianceReaderProtocol {
  func issuerDisplays(batchId: UUID) async throws -> [ActivityActorDisplay] {
    throw UnregisteredActivityServiceError.notRegistered
  }

  func verifierDisplays(requestObject: Data) async throws -> [ActivityActorDisplay] {
    throw UnregisteredActivityServiceError.notRegistered
  }

  func callAsFunction(batchItemId: UUID, claimPaths: [ClaimsPathPointer], status: CredentialStatus) async throws -> ActivityDetailCredential {
    throw UnregisteredActivityServiceError.notRegistered
  }

  func callAsFunction(requestObject: Data, batchItemId: UUID) async throws -> [ClaimsPathPointer] {
    throw UnregisteredActivityServiceError.notRegistered
  }

  func callAsFunction(statement: Data?, actorDid: String) throws -> ActivityActorCompliance {
    throw UnregisteredActivityServiceError.notRegistered
  }
}

// MARK: - UnregisteredActivityServiceError

enum UnregisteredActivityServiceError: String, AppError {
  case notRegistered = "AC002"

  var failureReason: String? {
    switch self {
    case .notRegistered: "Activity service implementation was not registered by the app"
    }
  }
}
