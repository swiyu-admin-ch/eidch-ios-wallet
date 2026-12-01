import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol VersionEnforcementRepositoryProtocol: Sendable {
  func fetchVersionEnforcement() async throws -> VersionEnforcement.Response
}
