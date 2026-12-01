import NavigatorUI

// MARK: - NonComplianceCheckpoints

public struct NonComplianceCheckpoints: NavigationCheckpoints {
  public static var reportSubmitted: NavigationCheckpoint<Bool> {
    checkpoint()
  }

  static var form: NavigationCheckpoint<NonComplianceFormCheckpointUpdate> {
    checkpoint()
  }
}

// MARK: - NonComplianceFormCheckpointUpdate

struct NonComplianceFormCheckpointUpdate: Hashable {
  let field: NonComplianceFormField
  let value: String
}
