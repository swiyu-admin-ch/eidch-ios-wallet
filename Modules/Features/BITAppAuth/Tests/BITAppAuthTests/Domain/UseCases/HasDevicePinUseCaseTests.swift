import FactoryKit
import Foundation
import Spyable
import XCTest
@testable import BITAppAuth
@testable import BITLocalAuthentication
@testable import BITTestingCore

final class HasDevicePinUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    registerMocks()
    useCase = HasDevicePinUseCase()
  }

  func testExecute_argumentsArePassed() {
    policyValidatorSpy.validatePolicyContextReturnValue = true

    _ = useCase()

    XCTAssertEqual(policyValidatorSpy.validatePolicyContextReceivedArguments?.policy, .deviceOwnerAuthentication)
  }

  func testExecute_policyIsValid_returnsTrue() {
    policyValidatorSpy.validatePolicyContextReturnValue = true

    let result = useCase()

    XCTAssertTrue(result)
  }

  func testExecute_policyIsNotValid_returnsFalse() {
    policyValidatorSpy.validatePolicyContextReturnValue = false

    let result = useCase()

    XCTAssertFalse(result)
  }

  func testExecute_policyThrowsError_returnsFalse() {
    policyValidatorSpy.validatePolicyContextThrowableError = TestingError.error

    let result = useCase()

    XCTAssertFalse(result)
  }

  // MARK: Private

  // swiftlint:disable all
  private var policyValidatorSpy: LocalAuthenticationPolicyValidatorProtocolSpy!
  private var contextSpy: LAContextProtocolSpy!
  private var useCase: HasDevicePinUseCase!

  // swiftlint:enable all

  private func registerMocks() {
    let policyValidatorSpy = LocalAuthenticationPolicyValidatorProtocolSpy()
    let contextSpy = LAContextProtocolSpy()
    self.policyValidatorSpy = policyValidatorSpy
    self.contextSpy = contextSpy
    Container.shared.localAuthenticationPolicyValidator.register { policyValidatorSpy }
    Container.shared.internalContext.register { contextSpy }
  }

}
