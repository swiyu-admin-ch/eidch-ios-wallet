import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol LoginRepositoryProtocol {
  @discardableResult
  func registerAttempt(_ number: Int, kind: AuthMethod) throws -> Int
  func getAttempts(kind: AuthMethod) -> Int
  func resetAttempts(kind: AuthMethod) throws
}
