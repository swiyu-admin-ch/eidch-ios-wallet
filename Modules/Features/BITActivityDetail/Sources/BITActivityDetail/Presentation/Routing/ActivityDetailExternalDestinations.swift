import BITActivity
import Foundation
import NavigatorUI

// MARK: - ActivityDetailExternalDestinations

public enum ActivityDetailExternalDestinations: NavigationViews {
  case presentationReport(PresentationReportInput)
  case issuanceReport(IssuanceReportInput)
}

// MARK: - PresentationReportInput

public struct PresentationReportInput: Hashable, Sendable {

  // MARK: Lifecycle

  init(evidence: PresentationActivityEvidence, actorDisplay: ActivityActorDisplay?) {
    self.evidence = evidence
    actorName = actorDisplay?.name
    actorImage = actorDisplay?.image
  }

  // MARK: Public

  public let evidence: PresentationActivityEvidence
  public let actorName: String?
  public let actorImage: Data?
}

// MARK: - IssuanceReportInput

public struct IssuanceReportInput: Hashable, Sendable {

  // MARK: Lifecycle

  init(evidence: IssuanceActivityEvidence, actorDisplay: ActivityActorDisplay?) {
    self.evidence = evidence
    actorName = actorDisplay?.name
    actorImage = actorDisplay?.image
  }

  // MARK: Public

  public let evidence: IssuanceActivityEvidence
  public let actorName: String?
  public let actorImage: Data?
}
