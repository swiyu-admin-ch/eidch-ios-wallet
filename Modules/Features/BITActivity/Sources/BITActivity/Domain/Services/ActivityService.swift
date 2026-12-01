import FactoryKit
import Foundation
import Spyable

// MARK: - ActivityServiceProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ActivityServiceProtocol: Sendable {
  func create(_ activity: Activity, credentialId: UUID) throws
}

// MARK: - ActivityService

struct ActivityService: ActivityServiceProtocol {
  func create(_ activity: Activity, credentialId: UUID) throws {
    guard try activityRepository.isActivityHistoryEnabled() else { return }
    _ = try activityRepository.create(activity, credentialId: credentialId)
  }

  @Injected(\.activityRepository) private var activityRepository
}
