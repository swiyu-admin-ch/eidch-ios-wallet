import FactoryKit
import Foundation
import Spyable

// MARK: - RegisterLoginAttemptUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol RegisterLoginAttemptUseCaseProtocol {
  @discardableResult
  func callAsFunction(kind: AuthMethod) throws -> Int
}

// MARK: - RegisterLoginAttemptUseCase

struct RegisterLoginAttemptUseCase: RegisterLoginAttemptUseCaseProtocol {

  @discardableResult
  func callAsFunction(kind: AuthMethod) throws -> Int {
    let value = repository.getAttempts(kind: kind) + 1
    return try repository.registerAttempt(value, kind: kind)
  }

  @Injected(\.loginRepository) private var repository: LoginRepositoryProtocol
}
