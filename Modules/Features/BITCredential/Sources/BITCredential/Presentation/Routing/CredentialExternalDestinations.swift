import BITNonCompliance
import NavigatorUI

public enum CredentialExternalDestinations: NavigationViews {
  case nonCompliantIssuerReport(evidence: NonComplianceIssuerEvidence, actor: NonComplianceActorDisplay?)
}
