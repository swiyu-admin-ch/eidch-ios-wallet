import BITActivity
import BITNonCompliance
import NavigatorUI

public enum PresentationExternalDestinations: NavigationViews {
  case declinedPresentationReport(evidence: PresentationActivityEvidence, actor: NonComplianceActorDisplay?)
  case unregisteredPresentationReport(evidence: PresentationActivityEvidence, actor: NonComplianceActorDisplay?)
}
