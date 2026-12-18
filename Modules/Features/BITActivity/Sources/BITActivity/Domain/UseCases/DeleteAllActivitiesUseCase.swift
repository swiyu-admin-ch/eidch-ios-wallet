import FactoryKit
import Foundation
import Spyable

// MARK: - DeleteAllActivitiesUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol DeleteAllActivitiesUseCaseProtocol: Sendable {
  func callAsFunction() async throws
}

// MARK: - DeleteAllActivitiesUseCase

struct DeleteAllActivitiesUseCase: DeleteAllActivitiesUseCaseProtocol {

  func callAsFunction() async throws {
    try await activityRepository.deleteAll()
  }

  // MARK: Private

  @Injected(\.activityRepository) private var activityRepository
}
