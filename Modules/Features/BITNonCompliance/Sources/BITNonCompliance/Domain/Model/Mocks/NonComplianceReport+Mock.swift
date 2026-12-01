#if DEBUG
import Foundation
@testable import BITCore

extension NonComplianceReport: Mockable {
  public struct Mock {
    public static let verifier = NonComplianceReport(
      type: .excessiveDataRequest,
      description: "description",
      context: "https://some-verifier.ch",
      email: "email@example.org",
      evidence: .verifier(.Mock.default))

    public static let issuer = NonComplianceReport(
      type: .illegalContentOrPurpose,
      description: "description",
      context: "",
      email: "",
      evidence: .issuer(.Mock.default))
  }
}
#endif
