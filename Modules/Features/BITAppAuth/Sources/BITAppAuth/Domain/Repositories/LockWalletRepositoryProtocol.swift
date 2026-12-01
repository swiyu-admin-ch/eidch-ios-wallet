import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol LockWalletRepositoryProtocol {
  func getLockedWalletTimeInterval() -> TimeInterval?
  func lockWallet() throws
  func unlockWallet() throws
}
