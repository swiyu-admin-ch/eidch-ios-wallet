import FactoryTesting
import Testing
@testable import BITAppAuth

@Suite(.container)
struct ValidatePinCodeRuleUseCaseTests {

  // MARK: Internal

  @Test(arguments: [
    "12345678",
    "123456789123456789123456789123456789123456789123456789123456789123456789123456789123456789",
    String(repeating: "1", count: 2048),
    " " + String(repeating: "1", count: 2048) + " ",
  ])
  func validPinCode_doesNotThrow(pinCode: String) {
    #expect(throws: Never.self) { try useCase(pinCode) }
  }

  @Test(arguments: ["", "         "])
  func emptyPinCode_throwsEmpty(pinCode: String) {
    #expect(throws: PinCodeError.empty) { try useCase(pinCode) }
  }

  @Test(arguments: ["1234", " 12345 "])
  func shortPinCode_throwsTooShort(pinCode: String) {
    #expect(throws: PinCodeError.tooShort) { try useCase(pinCode) }
  }

  @Test
  func longPinCode_throwsTooLong() {
    let pinCode = String(repeating: "1", count: 2049)
    #expect(throws: PinCodeError.tooLong) { try useCase(pinCode) }
  }

  // MARK: Private

  private let useCase = ValidatePinCodeRuleUseCase()
}
