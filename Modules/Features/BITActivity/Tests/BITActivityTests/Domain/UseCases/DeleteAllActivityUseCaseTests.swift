// swiftlint:disable implicitly_unwrapped_optional
import FactoryKit
import Spyable
import XCTest
@testable import BITActivity
@testable import BITTestingCore

final class DeleteAllActivityUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    Container.shared.reset()
    registerMocks()
    useCase = DeleteAllActivitiesUseCase()
  }

  func testCallAsFunction_success_callsCount() throws {
    try useCase()

    XCTAssertEqual(repositorySpy.deleteAllCallsCount, 1)
  }

  func testCallAsFunction_repositoryError_throwsError() throws {
    repositorySpy.deleteAllThrowableError = TestingError.error

    XCTAssertThrowsError(try useCase()) { error in
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  // MARK: Private

  private var repositorySpy: ActivityRepositoryProtocolSpy!

  private var useCase: DeleteAllActivitiesUseCase!

  private func registerMocks() {
    let repositorySpy = ActivityRepositoryProtocolSpy()
    self.repositorySpy = repositorySpy
    Container.shared.activityRepository.register { repositorySpy }
  }
}
