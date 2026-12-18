// swiftlint:disable implicitly_unwrapped_optional
import FactoryKit
import Foundation
import Testing
@testable import BITAppAuth
@testable import BITCore
@testable import BITL10n
@testable import BITTestingCore

@MainActor
@Suite(.container)
struct NewPinCodeViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    viewModel = NewPinCodeViewModel(router: router)
  }

  // MARK: Internal

  @Test
  func initialState() {
    #expect(viewModel.pinCode.isEmpty)
    #expect(viewModel.toast == nil)
    #expect(viewModel.errorMessage == nil)
    #expect(router.context.uniquePassphrase != nil)
    #expect(router.context.newPinCodeDelegate != nil)
    #expect(router.context.newPinCode == nil)
    #expect(viewModel.isSubmitEnabled == false)
  }

  @Test
  mutating func submit_validPin_navigatesToConfirmWithPin() {
    viewModel.pinCode = pinCode

    viewModel.submit()

    #expect(viewModel.pinCode == pinCode)
    #expect(router.context.uniquePassphrase == uniquePassphrase)
    #expect(router.confirmNewPinCodeCalled)
    #expect(router.context.newPinCode == pinCode)
  }

  @Test
  mutating func submit_invalidPin_doesNothing() {
    viewModel.submit()

    #expect(viewModel.pinCode.isEmpty)
    #expect(router.context.uniquePassphrase == uniquePassphrase)
    #expect(!router.confirmNewPinCodeCalled)
    #expect(router.context.newPinCode == nil)
  }

  @Test(arguments: ["", "12345", " 12345", " 12345 ", "123 4"])
  mutating func isSubmitEnabled_invalidPin_returnsFalse(pinCode: String) {
    viewModel.pinCode = pinCode

    #expect(!viewModel.isSubmitEnabled)
  }

  @Test(arguments: ["123456", " 123456", " 123456 ", "123 45"])
  mutating func isSubmitEnabled_validPin_returnsTrue(pinCode: String) {
    viewModel.pinCode = pinCode

    #expect(viewModel.isSubmitEnabled)
  }

  @Test
  mutating func submit_tooLongPin_showsError() {
    viewModel.pinCode = String(repeating: "1", count: 2049)

    viewModel.submit()

    #expect(viewModel.errorMessage == L10n.tkGlobalPasswordInputErrorTooLong(2048))
    #expect(!router.confirmNewPinCodeCalled)
    #expect(router.context.newPinCode == nil)
  }

  @Test
  func didFail_createsToast() {
    viewModel.didFail(displayCode: displayCode)

    #expect(viewModel.toast?.message.contains(displayCode) == true)
  }

  // MARK: Private

  private let pinCode = "123456"
  private let uniquePassphrase = Data("234567".utf8)
  private let displayCode = "displayCode"

  private var viewModel: NewPinCodeViewModel!
  private var router: ChangePinRouterMock!

  private mutating func registerMocks() {
    let router = ChangePinRouterMock()
    router.context.uniquePassphrase = uniquePassphrase

    Container.shared.pinCodeMinimumSize.register { 6 }
    Container.shared.pinCodeMaximumSize.register { 2048 }

    self.router = router
  }
}
