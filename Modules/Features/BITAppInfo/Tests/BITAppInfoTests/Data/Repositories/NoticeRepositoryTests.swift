import BITDataStore
import BITEntities
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITAppInfo

@Suite(.container)
struct NoticeRepositoryTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())

    let appVersionRepositorySpy = AppVersionRepositoryProtocolSpy()
    Container.shared.appVersionRepository.register { appVersionRepositorySpy }
    self.appVersionRepositorySpy = appVersionRepositorySpy
    Container.shared.notices.register { Self.notices }

    appVersionRepositorySpy.getVersionReturnValue = Self.currentVersionMock

    repository = NoticeRepository()
  }

  // MARK: Internal

  @Test
  func getAll_withoutPersistedState_filtersAndSortsByVersion() async throws {
    let notices = try await repository.getAll()

    #expect(notices == [.Mock.showIfNoEntry, .Mock.sample])
  }

  @Test
  func getAll_hiddenNotice_isExcluded() async throws {
    try createState(id: Notice.Mock.sample.id, show: false)

    let notices = try await repository.getAll()

    #expect(notices == [.Mock.showIfNoEntry])
  }

  @Test
  func getAll_explicitlyVisibleNotice_isIncluded() async throws {
    try createState(id: Notice.Mock.sample.id, show: true)

    let notices = try await repository.getAll()

    #expect(notices == [.Mock.showIfNoEntry, .Mock.sample])
  }

  @Test
  func getAll_withoutStateAndShowIfNoEntryFalse_isExcluded() async throws {
    Container.shared.notices.register { [.Mock.hiddenIfNoEntry] }
    let repository = NoticeRepository()

    let notices = try await repository.getAll()

    #expect(notices.isEmpty == true)
  }

  @Test
  func hide_createsHiddenStateEntity() async throws {
    let id = Notice.Mock.sample.id

    try await repository.hide(id)

    let entity = realm.object(ofType: NoticeStateEntity.self, forPrimaryKey: id)

    realm.refresh()
    #expect(realm.objects(NoticeStateEntity.self).count == 1)
    #expect(entity?.show == false)
  }

  @Test
  func hide_existingState_overwritesToHidden() async throws {
    let id = Notice.Mock.sample.id

    try createState(id: id, show: true)

    try await repository.hide(id)

    realm.refresh()
    let entity = realm.object(ofType: NoticeStateEntity.self, forPrimaryKey: id)

    #expect(realm.objects(NoticeStateEntity.self).count == 1)
    #expect(entity?.show == false)
  }

  // MARK: Private

  private static let currentVersionMock = Version("2.0.0")

  private static let notices: [Notice] = [
    .Mock.sample,
    .Mock.showIfNoEntry,
    .Mock.futureNotice,
  ]

  private let realm: Realm
  private let repository: NoticeRepositoryProtocol
  private let appVersionRepositorySpy: AppVersionRepositoryProtocolSpy

  private func createState(id: String, show: Bool) throws {
    let entity = NoticeStateEntity()
    entity.id = id
    entity.show = show

    try realm.write {
      realm.add(entity, update: .modified)
    }
  }
}
