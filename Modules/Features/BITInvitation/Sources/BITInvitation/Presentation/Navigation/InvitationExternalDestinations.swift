import BITNonCompliance
import BITPresentation
import NavigatorUI

public enum InvitationExternalDestinations: NavigationViews {
  case presentation(AuthorizationRequestContext)
  case declinedOfferReport(evidence: NonComplianceIssuerEvidence, actor: NonComplianceActorDisplay?)
}
