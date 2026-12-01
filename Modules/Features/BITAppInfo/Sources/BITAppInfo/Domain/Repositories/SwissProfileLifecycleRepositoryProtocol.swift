import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol SwissProfileLifecycleRepositoryProtocol: Sendable {
  func fetchSwissProfiles(_ type: SwissProfile.ProfileType) async throws -> [SwissProfile]
}
