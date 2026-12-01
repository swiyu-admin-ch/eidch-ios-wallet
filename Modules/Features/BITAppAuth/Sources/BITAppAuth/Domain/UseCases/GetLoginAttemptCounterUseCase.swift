import FactoryKit
import Foundation
import Spyable

// MARK: - GetLoginAttemptCounterUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetLoginAttemptCounterUseCaseProtocol {
  func callAsFunction(kind: AuthMethod) throws -> Int
}

// MARK: - GetLoginAttemptCounterUseCase

struct GetLoginAttemptCounterUseCase: GetLoginAttemptCounterUseCaseProtocol {

  func callAsFunction(kind: AuthMethod) throws -> Int {
    repository.getAttempts(kind: kind)
  }

  @Injected(\.loginRepository) private var repository: LoginRepositoryProtocol
}
