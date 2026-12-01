import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - LockWalletUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol LockWalletUseCaseProtocol {
  func callAsFunction() throws
}

// MARK: - LockWalletUseCase

struct LockWalletUseCase: LockWalletUseCaseProtocol {

  // MARK: Internal

  func callAsFunction() throws {
    try repository.lockWallet()
  }

  // MARK: Private

  @Injected(\.lockWalletRepository) private var repository: LockWalletRepositoryProtocol
}

// MARK: - MockLockWalletUseCase

#if DEBUG || targetEnvironment(simulator)
struct MockLockWalletUseCase: LockWalletUseCaseProtocol {
  func callAsFunction() throws {}
}
#endif
