import BITActivity
import BITCore
import BITNonCompliance

extension ActorCompliance {
  public var actorComplianceStatus: ActorComplianceStatus {
    switch self {
    case .compliant: .compliant
    case .notCompliant: .notCompliant
    }
  }

  public var nonComplianceReasonDisplays: [NonComplianceReasonDisplay] {
    guard case .notCompliant(let reason) = self else { return [] }
    return reason?.getAllDisplays().map {
      NonComplianceReasonDisplay(locale: $0.key, reason: $0.value)
    } ?? []
  }
}
