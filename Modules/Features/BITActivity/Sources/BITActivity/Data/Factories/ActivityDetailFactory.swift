import BITCore
import BITCredentialShared
import Foundation
import Spyable

// MARK: - ActivityDetailFactoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ActivityDetailFactoryProtocol: Sendable {
  func callAsFunction(
    _ record: ActivityDetailRecord,
    actorDisplays: [ActivityActorDisplay],
    actorTrust: ActorTrust,
    actorCompliance: ActivityActorCompliance,
    credential: ActivityDetailCredential)
    -> ActivityDetail
}

// MARK: - ActivityDetailFactory

struct ActivityDetailFactory: ActivityDetailFactoryProtocol {

  // MARK: Internal

  func callAsFunction(
    _ record: ActivityDetailRecord,
    actorDisplays: [ActivityActorDisplay],
    actorTrust: ActorTrust,
    actorCompliance: ActivityActorCompliance,
    credential: ActivityDetailCredential)
    -> ActivityDetail
  {
    ActivityDetail(
      id: record.id,
      type: record.type,
      createdAt: record.createdAt,
      actorDisplay: actorDisplays.findActorDisplayWithFallback(),
      actorTrust: actorTrust,
      actorCompliance: actorCompliance.status,
      nonComplianceReasonDisplay: actorCompliance.reasons.findDisplayWithFallback(),
      credential: credential,
      reportEvidence: reportEvidence(of: record))
  }

  // MARK: Private

  private func reportEvidence(of record: ActivityDetailRecord) -> ActivityReportEvidence {
    switch record {
    case .issuance(let issuance): .issuance(IssuanceActivityEvidence(issuance))
    case .presentation(let presentation): .presentation(PresentationActivityEvidence(presentation))
    }
  }
}

// MARK: - ActivityDetailRecord

extension ActivityDetailRecord {

  var id: UUID {
    switch self {
    case .issuance(let issuance): issuance.id
    case .presentation(let presentation): presentation.id
    }
  }

  var type: ActivityType {
    switch self {
    case .issuance: .issuance
    case .presentation(let presentation): presentation.type
    }
  }

  var createdAt: Date {
    switch self {
    case .issuance(let issuance): issuance.createdAt
    case .presentation(let presentation): presentation.createdAt
    }
  }
}
