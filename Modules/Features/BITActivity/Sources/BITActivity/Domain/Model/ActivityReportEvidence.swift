public enum ActivityReportEvidence: Codable, Equatable, Sendable {
  case presentation(PresentationActivityEvidence)
  case issuance(IssuanceActivityEvidence)
}
