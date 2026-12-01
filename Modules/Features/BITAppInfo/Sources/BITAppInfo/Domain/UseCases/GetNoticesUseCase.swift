import FactoryKit
import Foundation
import Spyable

// MARK: - GetNoticesUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetNoticesUseCaseProtocol: Sendable {
  func callAsFunction() async throws -> [Notice]
}

// MARK: - GetNoticesUseCase

struct GetNoticesUseCase: GetNoticesUseCaseProtocol {

  func callAsFunction() async throws -> [Notice] {
    try await noticeRepository.getAll()
  }

  @Injected(\.noticeRepository) private var noticeRepository
}
