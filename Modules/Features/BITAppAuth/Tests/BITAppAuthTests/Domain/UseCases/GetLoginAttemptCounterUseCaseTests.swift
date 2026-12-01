import BITCore
import FactoryKit
import Foundation
import Spyable
import XCTest
@testable import BITAppAuth

final class GetLoginAttemptCounterUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    let repository = LoginRepositoryProtocolSpy()
    self.repository = repository

    Container.shared.loginRepository.register { repository }

    useCase = GetLoginAttemptCounterUseCase()
  }

  func testHappyPath_biometric() throws {
    let biometricAttempt = 1
    repository.getAttemptsKindReturnValue = biometricAttempt

    let result = try useCase(kind: .biometric)

    XCTAssertTrue(repository.getAttemptsKindCalled)
    XCTAssertEqual(repository.getAttemptsKindCallsCount, 1)
    XCTAssertEqual(repository.getAttemptsKindReceivedKind, .biometric)
    XCTAssertEqual(result, biometricAttempt)
  }

  func testHappyPath_pin() throws {
    let pinAttempt = 1
    repository.getAttemptsKindReturnValue = pinAttempt

    let result = try useCase(kind: .appPin)

    XCTAssertTrue(repository.getAttemptsKindCalled)
    XCTAssertEqual(repository.getAttemptsKindCallsCount, 1)
    XCTAssertEqual(repository.getAttemptsKindReceivedKind, .appPin)
    XCTAssertEqual(result, pinAttempt)
  }

  // MARK: Private

  // swiftlint:disable all
  private var useCase: GetLoginAttemptCounterUseCase!
  private var repository: LoginRepositoryProtocolSpy!
  // swiftlint:enable all

}
