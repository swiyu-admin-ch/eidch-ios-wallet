import BITActivity

// MARK: - NonComplianceReportEvidence

enum NonComplianceReportEvidence: Hashable, Sendable {
  case verifier(PresentationActivityEvidence)
  case issuer(NonComplianceIssuerEvidence)

  var reportTypes: [NonComplianceReportType] {
    switch self {
    case .verifier: [.falseIdentityVerifier, .excessiveDataRequest, .other]
    case .issuer: [.falseIdentity, .dubiousCredentialIssuance, .sensitiveDataNotDeclared, .illegalContentOrPurpose, .other]
    }
  }
}
