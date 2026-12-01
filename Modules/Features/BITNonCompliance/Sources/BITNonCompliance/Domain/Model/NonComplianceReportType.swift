import Foundation

// MARK: - NonComplianceReportType

enum NonComplianceReportType: String, Identifiable, CaseIterable, Codable, Sendable {
  case excessiveDataRequest = "ExcessiveDataRequest"
  case falseIdentityVerifier = "FalseIdentityVerifier"
  case verificationNotRegistered = "VerificationNotRegistered"
  case falseIdentity = "FalseIdentity"
  case dubiousCredentialIssuance = "DubiousCredentialIssuance"
  case sensitiveDataNotDeclared = "SensitiveDataNotDeclared"
  case illegalContentOrPurpose = "IllegalContentOrPurpose"
  case other = "Other"

  var id: String {
    rawValue
  }
}

extension NonComplianceReportType {
  var transmitsIssuedCredential: Bool {
    self == .illegalContentOrPurpose
  }
}
