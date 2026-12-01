import Foundation

public struct NonComplianceReport: Equatable, Sendable {
  let type: NonComplianceReportType
  let description: String
  let context: String
  let email: String
  let evidence: NonComplianceReportEvidence
}
