import NavigatorUI

// MARK: - Checkpoints

public struct Checkpoints: NavigationCheckpoints {

  public static var home: NavigationCheckpoint<HomeCheckpointsState?> {
    checkpoint()
  }
}

// MARK: - HomeCheckpointsState

public enum HomeCheckpointsState: Hashable {
  case acceptCredential
  case declineCredential
  case nonComplianceReportSent
  case deletedCredential
  case startRequestCasePolling(caseId: String)
}

// MARK: - Navigator

extension Navigator {
  public func returnToHomeSafely(with state: HomeCheckpointsState? = nil) {
    returnToCheckpointSafely(Checkpoints.home, value: state)
  }
}
