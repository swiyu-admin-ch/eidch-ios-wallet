import BITL10n

extension NonComplianceReportType {

  var title: String {
    switch self {
    case .excessiveDataRequest: L10n.tkNonComplianceListExcessiveDataTitle
    case .falseIdentity,
         .falseIdentityVerifier: L10n.nonComplianceReportTypeFalseIdentityTitle
    case .verificationNotRegistered: L10n.nonComplianceReportTypeVerificationNotRegisteredTitle
    case .dubiousCredentialIssuance: L10n.nonComplianceReportTypeDubiousCredentialIssuanceTitle
    case .sensitiveDataNotDeclared: L10n.nonComplianceReportTypeSensitiveDataNotDeclaredTitle
    case .illegalContentOrPurpose: L10n.nonComplianceReportTypeIllegalContentOrPurposeTitle
    case .other: L10n.nonComplianceReportTypeOtherTitle
    }
  }

  var body: String {
    switch self {
    case .excessiveDataRequest: L10n.tkNonComplianceListExcessiveDataBody
    case .falseIdentityVerifier: L10n.nonComplianceReportTypeFalseIdentityVerifierBody
    case .falseIdentity: L10n.nonComplianceReportTypeFalseIdentityIssuerBody
    case .verificationNotRegistered: L10n.nonComplianceReportTypeVerificationNotRegisteredBody
    case .dubiousCredentialIssuance: L10n.nonComplianceReportTypeDubiousCredentialIssuanceBody
    case .sensitiveDataNotDeclared: L10n.nonComplianceReportTypeSensitiveDataNotDeclaredBody
    case .illegalContentOrPurpose: L10n.nonComplianceReportTypeIllegalContentOrPurposeBody
    case .other: L10n.nonComplianceReportTypeOtherBody
    }
  }

  var sensitiveDataWarning: String? {
    transmitsIssuedCredential ? L10n.nonComplianceReportFormSensitiveDataWarningBody : nil
  }
}
