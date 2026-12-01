import Combine
import FactoryKit
import Foundation
import Spyable

// MARK: - GetActivityHistoryEnabledSubjectUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetActivityHistoryEnabledSubjectUseCaseProtocol {
  func callAsFunction() -> CurrentValueSubject<Bool, Never>
}

// MARK: - GetActivityHistoryEnabledSubjectUseCase

struct GetActivityHistoryEnabledSubjectUseCase: GetActivityHistoryEnabledSubjectUseCaseProtocol {

  func callAsFunction() -> CurrentValueSubject<Bool, Never> {
    activityRepository.activityHistoryEnabledSubject
  }

  // MARK: Private

  @Injected(\.activityRepository) private var activityRepository
}
