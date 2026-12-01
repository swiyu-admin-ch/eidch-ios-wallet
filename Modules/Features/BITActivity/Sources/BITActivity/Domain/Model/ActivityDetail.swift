import Foundation

// MARK: - ActivityDetail

public struct ActivityDetail: Identifiable, Codable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(
    id: UUID,
    type: ActivityType,
    createdAt: Date,
    actorDisplay: ActivityActorDisplay?,
    actorTrust: ActorTrust,
    actorCompliance: ActorComplianceStatus,
    nonComplianceReasonDisplay: NonComplianceReasonDisplay?,
    credential: ActivityDetailCredential,
    reportEvidence: ActivityReportEvidence)
  {
    self.id = id
    self.type = type
    self.createdAt = createdAt
    self.actorDisplay = actorDisplay
    self.actorTrust = actorTrust
    self.actorCompliance = actorCompliance
    self.nonComplianceReasonDisplay = nonComplianceReasonDisplay
    self.credential = credential
    self.reportEvidence = reportEvidence
  }

  // MARK: Public

  public let id: UUID
  public let type: ActivityType
  public let createdAt: Date
  public let actorDisplay: ActivityActorDisplay?
  public let actorTrust: ActorTrust
  public let actorCompliance: ActorComplianceStatus
  public let nonComplianceReasonDisplay: NonComplianceReasonDisplay?
  public let credential: ActivityDetailCredential
  public let reportEvidence: ActivityReportEvidence
}
