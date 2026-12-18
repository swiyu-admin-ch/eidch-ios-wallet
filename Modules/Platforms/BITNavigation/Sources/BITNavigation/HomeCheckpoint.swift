public enum HomeCheckpointsState: Hashable {
  case acceptCredential
  case declineCredential
  case nonComplianceReportSent
  case deletedCredential
  case startRequestCasePolling(caseId: String)
  case refresh
}
