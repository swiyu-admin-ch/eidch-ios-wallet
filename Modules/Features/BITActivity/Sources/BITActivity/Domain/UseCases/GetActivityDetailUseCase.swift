import BITCore
import FactoryKit
import Foundation
import Spyable

// MARK: - GetActivityDetailUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetActivityDetailUseCaseProtocol: Sendable {
  func callAsFunction(_ activityId: UUID) async throws -> ActivityDetail
}

// MARK: - GetActivityDetailUseCase

struct GetActivityDetailUseCase: GetActivityDetailUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(_ activityId: UUID) async throws -> ActivityDetail {
    let record = try await activityRepository.getDetail(activityId)
    return switch record {
    case .issuance(let issuance): try await detail(of: issuance, record: record)
    case .presentation(let presentation): try await detail(of: presentation, record: record)
    }
  }

  // MARK: Private

  @Injected(\.activityRepository) private var activityRepository
  @Injected(\.activityActorDisplayRenderer) private var activityActorDisplayRenderer
  @Injected(\.activityCredentialRenderer) private var activityCredentialRenderer
  @Injected(\.presentedClaimsResolver) private var presentedClaimsResolver
  @Injected(\.actorComplianceReader) private var actorComplianceReader
  @Injected(\.checkAppRequestDetector) private var checkAppRequestDetector
  @Injected(\.activityDetailFactory) private var activityDetailFactory

  private func detail(of issuance: IssuanceActivityRecord, record: ActivityDetailRecord) async throws -> ActivityDetail {
    guard let itemId = issuance.displayedItemId else { throw GetActivityDetailError.credentialItemNotFound }

    let actorCompliance = try actorComplianceReader(statement: issuance.complianceStatement, actorDid: issuance.issuerDid)
    let actorDisplays = try await activityActorDisplayRenderer.issuerDisplays(batchId: issuance.batchId)
    let credential = try await activityCredentialRenderer(batchItemId: itemId, claimPaths: [], status: issuance.status)
    return activityDetailFactory(
      record,
      actorDisplays: actorDisplays,
      actorTrust: .trusted,
      actorCompliance: actorCompliance,
      credential: credential)
  }

  private func detail(of presentation: PresentationActivityRecord, record: ActivityDetailRecord) async throws -> ActivityDetail {
    guard let requestObject = presentation.requestObject else { throw GetActivityDetailError.requestObjectNotFound }
    guard let itemId = presentation.presentedItemId else { throw GetActivityDetailError.credentialItemNotFound }

    let isCheckApp = try checkAppRequestDetector(requestObject)
    let actorCompliance = isCheckApp
      ? ActivityActorCompliance(status: .compliant, reasons: [])
      : try actorComplianceReader(statement: presentation.complianceStatement, actorDid: presentation.verifierDid)
    let actorDisplays = try await activityActorDisplayRenderer.verifierDisplays(requestObject: requestObject)
    let claimPaths = try await presentedClaimsResolver(requestObject: requestObject, batchItemId: itemId)
    let credential = try await activityCredentialRenderer(batchItemId: itemId, claimPaths: claimPaths, status: presentation.status)
    return activityDetailFactory(
      record,
      actorDisplays: actorDisplays,
      actorTrust: isCheckApp ? .trustedCheckApp : .trusted,
      actorCompliance: actorCompliance,
      credential: credential)
  }
}

// MARK: - GetActivityDetailError

enum GetActivityDetailError: String, AppError {
  case requestObjectNotFound = "AC005"
  case credentialItemNotFound = "AC006"

  var failureReason: String? {
    switch self {
    case .requestObjectNotFound: "Request object of the presentation activity was not found in database"
    case .credentialItemNotFound: "Credential item of the activity was not found in database"
    }
  }
}
