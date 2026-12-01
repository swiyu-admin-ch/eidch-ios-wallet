import FactoryKit
import Foundation
import Spyable

// MARK: - UpdateAnalyticStatusUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol UpdateAnalyticStatusUseCaseProtocol: Sendable {
  func callAsFunction(isAllowed: Bool) async
}

// MARK: - UpdateAnalyticStatusUseCase

struct UpdateAnalyticStatusUseCase: UpdateAnalyticStatusUseCaseProtocol {

  func callAsFunction(isAllowed: Bool) async {
    await analyticsRepository.allowAnalytics(isAllowed)
  }

  @Injected(\.analyticsRepository) private var analyticsRepository: AnalyticsRepositoryProtocol
}
