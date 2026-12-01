import Foundation
import Spyable

@Spyable
public protocol BackupRepositoryProtocol: Sendable {
  func getRecoveryKey() throws -> String
  func rotateRecoveryKey() throws -> String
  func getLastCreatedAt() throws -> Date?
  func updateLastCreatedAt() throws
}
