import FactoryKit
import Foundation
import Spyable

// MARK: - IsUserLoggedInUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol IsUserLoggedInUseCaseProtocol {
  func callAsFunction() -> Bool
}

// MARK: - IsUserLoggedInUseCase

struct IsUserLoggedInUseCase: IsUserLoggedInUseCaseProtocol {
  func callAsFunction() -> Bool {
    userSession.isLoggedIn
  }

  @Injected(\.userSession) private var userSession: Session
}
