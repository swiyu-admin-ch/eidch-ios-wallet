import Combine
import Foundation
import Spyable

// MARK: - ActivityRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ActivityRepositoryProtocol: Sendable {
  func getAll(for credentialId: UUID, limit: Int) async throws -> [ActivityRecord]
  func getDetail(_ id: UUID) async throws -> ActivityDetailRecord
  func delete(_ id: UUID) async throws
  func deleteAll() async throws

  func isActivityHistoryEnabled() throws -> Bool
  var activityHistoryEnabledSubject: CurrentValueSubject<Bool, Never> { get }
  func setActivityHistoryEnabled(_ isEnabled: Bool) throws
}
