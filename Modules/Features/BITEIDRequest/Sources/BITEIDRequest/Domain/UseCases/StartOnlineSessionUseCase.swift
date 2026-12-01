import FactoryKit
import Spyable

// MARK: - StartOnlineSessionUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol StartOnlineSessionUseCaseProtocol: Sendable {
  func execute(for caseId: String) async throws
}

// MARK: - StartOnlineSessionUseCase

struct StartOnlineSessionUseCase: StartOnlineSessionUseCaseProtocol {
  func execute(for caseId: String) async throws {
    try await sidRepository.startOnlineSession(caseId: caseId)
  }

  @Injected(\.sidRepository) private var sidRepository: SIDRepositoryProtocol
}
