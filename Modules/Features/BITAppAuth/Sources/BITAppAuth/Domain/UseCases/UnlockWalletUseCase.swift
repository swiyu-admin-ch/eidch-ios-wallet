import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - UnlockWalletUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol UnlockWalletUseCaseProtocol {
  func callAsFunction() throws
}

// MARK: - UnlockWalletUseCase

struct UnlockWalletUseCase: UnlockWalletUseCaseProtocol {

  // MARK: Internal

  func callAsFunction() throws {
    try repository.unlockWallet()
  }

  // MARK: Private

  @Injected(\.lockWalletRepository) private var repository: LockWalletRepositoryProtocol
}
