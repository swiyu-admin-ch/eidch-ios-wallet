import BITEntities
import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol NoticeRepositoryProtocol: Sendable {
  func getAll() async throws -> [Notice]
  func hide(_ id: String) async throws
}
