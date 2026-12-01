import BITActivity
import NavigatorUI
import SwiftUI

public enum NonComplianceDestinations: NavigationDestination {
  case presentationActivityReport(evidence: PresentationActivityEvidence, actor: NonComplianceActorDisplay?)
  case issuanceActivityReport(evidence: IssuanceActivityEvidence, actor: NonComplianceActorDisplay?)
  case issuedCredentialReport(evidence: NonComplianceIssuerEvidence, actor: NonComplianceActorDisplay?)
  case declinedOfferReport(evidence: NonComplianceIssuerEvidence, actor: NonComplianceActorDisplay?)
  case declinedPresentationReport(evidence: PresentationActivityEvidence, actor: NonComplianceActorDisplay?)
  case unregisteredPresentationReport(evidence: PresentationActivityEvidence, actor: NonComplianceActorDisplay?)

  // MARK: Public

  public var method: NavigationMethod {
    switch self {
    case .issuanceActivityReport,
         .issuedCredentialReport,
         .presentationActivityReport: .managedSheet
    case .declinedOfferReport,
         .declinedPresentationReport,
         .unregisteredPresentationReport: .push
    }
  }

  @ViewBuilder
  public var body: some View {
    switch self {
    case .unregisteredPresentationReport:
      NonComplianceFormView(reportType: .verificationNotRegistered, subject: subject)
    case .declinedOfferReport,
         .declinedPresentationReport,
         .issuanceActivityReport,
         .issuedCredentialReport,
         .presentationActivityReport:
      NonComplianceReportTypeSelectionView(subject: subject)
    }
  }

  // MARK: Private

  private var subject: NonComplianceReportSubject {
    switch self {
    case .declinedPresentationReport(let evidence, let actor),
         .presentationActivityReport(let evidence, let actor),
         .unregisteredPresentationReport(let evidence, let actor):
      NonComplianceReportSubject(evidence: .verifier(evidence), actorDisplay: actor)
    case .issuanceActivityReport(let evidence, let actor):
      NonComplianceReportSubject(evidence: .issuer(NonComplianceIssuerEvidence(evidence)), actorDisplay: actor)
    case .declinedOfferReport(let evidence, let actor),
         .issuedCredentialReport(let evidence, let actor):
      NonComplianceReportSubject(evidence: .issuer(evidence), actorDisplay: actor)
    }
  }
}
