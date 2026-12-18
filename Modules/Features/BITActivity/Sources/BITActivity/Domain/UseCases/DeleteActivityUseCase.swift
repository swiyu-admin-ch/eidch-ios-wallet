import FactoryKit
import Foundation
import Spyable

// MARK: - DeleteActivityUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol DeleteActivityUseCaseProtocol: Sendable {
  func callAsFunction(_ activityId: UUID) async throws
}

// MARK: - DeleteActivityUseCase

struct DeleteActivityUseCase: DeleteActivityUseCaseProtocol {

  func callAsFunction(_ activityId: UUID) async throws {
    try await activityRepository.delete(activityId)
  }

  // MARK: Private

  @Injected(\.activityRepository) private var activityRepository
}
