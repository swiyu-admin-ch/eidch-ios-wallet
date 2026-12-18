import Foundation

public struct ActivityActorCompliance: Equatable, Sendable {

  // MARK: Lifecycle

  public init(status: ActorComplianceStatus, reasons: [NonComplianceReasonDisplay]) {
    self.status = status
    self.reasons = reasons
  }

  // MARK: Public

  public let status: ActorComplianceStatus
  public let reasons: [NonComplianceReasonDisplay]
}
