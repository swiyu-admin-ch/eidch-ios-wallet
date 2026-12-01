import BITCore
import BITDataStore
import BITEntities
import FactoryKit
import Foundation
import Spyable

// MARK: - NoticeRepository

struct NoticeRepository: NoticeRepositoryProtocol {

  // MARK: Internal

  func getAll() async throws -> [Notice] {
    let currentVersion = try appVersionRepository.getVersion()
    let visibilityById = try getVisibilityById()
    return notices
      .filter { isVisible($0, currentVersion: currentVersion, visibilityById: visibilityById) }
      .sorted { $0.sinceVersion > $1.sinceVersion }
  }

  func hide(_ id: String) async throws {
    let entity = NoticeStateEntity()
    entity.id = id
    entity.show = false
    try database.save(entity)
  }

  // MARK: Private

  @Injected(\.dataStore) private var database
  @Injected(\.appVersionRepository) private var appVersionRepository
  @Injected(\.notices) private var notices

  private func getVisibilityById() throws -> [String: Bool] {
    let showById = try database
      .get(NoticeStateEntity.self)
      .map { ($0.id, $0.show) }
    return Dictionary(uniqueKeysWithValues: showById)
  }

  private func isVisible(_ notice: Notice, currentVersion: Version, visibilityById: [String: Bool]) -> Bool {
    guard notice.sinceVersion <= currentVersion else {
      return false
    }

    if let isVisible = visibilityById[notice.id] {
      return isVisible
    }

    return notice.defaultVisibility
  }
}
