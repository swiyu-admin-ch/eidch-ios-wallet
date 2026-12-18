public enum ActivityDetailRecord: Equatable, Sendable {
  case issuance(IssuanceActivityRecord)
  case presentation(PresentationActivityRecord)
}
