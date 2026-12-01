import BITEntities
import FactoryKit
import Foundation
import Spyable

// MARK: - ActivityDetailFactoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ActivityDetailFactoryProtocol: Sendable {
  func callAsFunction(_ entity: CredentialActivityEntity) throws -> ActivityDetail
}

// MARK: - ActivityDetailFactory

struct ActivityDetailFactory: ActivityDetailFactoryProtocol {

  // MARK: Internal

  func callAsFunction(_ entity: CredentialActivityEntity) throws -> ActivityDetail {
    let type = ActivityType(rawValue: entity.type) ?? .issuance
    return ActivityDetail(
      id: entity.id,
      type: type,
      createdAt: entity.createdAt,
      actorDisplay: entity.actorDisplays.findDisplayWithFallback().flatMap(activityActorDisplayFactory.callAsFunction),
      actorTrust: ActorTrust(rawValue: entity.actorTrust) ?? .unknown,
      actorCompliance: ActorComplianceStatus(rawValue: entity.actorCompliance) ?? .unknown,
      nonComplianceReasonDisplay: entity.nonComplianceReasonDisplays.findDisplayWithFallback().flatMap(nonComplianceReasonDisplayFactory.callAsFunction),
      credential: activityDetailCredentialFactory(entity, paths: entity.claims.map(\.path)),
      reportEvidence: reportEvidence(for: type, from: entity))
  }

  // MARK: Private

  @Injected(\.activityDetailCredentialFactory) private var activityDetailCredentialFactory
  @Injected(\.activityActorDisplayFactory) private var activityActorDisplayFactory
  @Injected(\.nonComplianceReasonDisplayFactory) private var nonComplianceReasonDisplayFactory

  private func reportEvidence(for type: ActivityType, from entity: CredentialActivityEntity) -> ActivityReportEvidence {
    switch type {
    case .issuance:
      .issuance(IssuanceActivityEvidence(entity))
    case .presentationAccepted,
         .presentationDeclined:
      .presentation(PresentationActivityEvidence(entity))
    }
  }
}
