import Foundation

// MARK: - ActorComplianceResult

public struct ActorComplianceResult: Equatable, Sendable {

  // MARK: Lifecycle

  public init(compliance: ActorCompliance, statement: Data? = nil) {
    self.compliance = compliance
    self.statement = statement
  }

  // MARK: Public

  public let compliance: ActorCompliance
  public let statement: Data?
}

extension ActorComplianceResult {
  public static let unavailable = ActorComplianceResult(compliance: .notCompliant(nil))
}
