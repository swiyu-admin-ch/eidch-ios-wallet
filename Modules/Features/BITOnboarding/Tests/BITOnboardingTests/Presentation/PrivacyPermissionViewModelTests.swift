import FactoryKit
import Foundation
import Spyable
import XCTest
@testable import BITOnboarding
@testable import BITSettings

@MainActor
final class PrivacyPermissionViewModelTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()

    let context = OnboardingContext()
    Container.shared.onboardingContext.register { context }
    self.context = context
    viewModel = PrivacyPermissionViewModel()

    XCTAssertFalse(context.analyticsOptIn) // Test default false on the analyticsOptIn
  }

  override func tearDown() {
    Container.shared.reset()
    super.tearDown()
  }

  func testAcceptPrivacyPolicy() async {
    await viewModel.updatePrivacyPolicy(to: true)

    XCTAssertTrue(context.analyticsOptIn)
    XCTAssertEqual(viewModel.destination, .pinCodeInformation)
  }

  func testDeclinePrivacyPolicy() async {
    await viewModel.updatePrivacyPolicy(to: false)

    XCTAssertFalse(context.analyticsOptIn)
    XCTAssertEqual(viewModel.destination, .pinCodeInformation)
  }

  // MARK: Private

  // swiftlint:disable all
  private var viewModel: PrivacyPermissionViewModel!
  private var context: OnboardingContext!
  // swiftlint:enable all

}
