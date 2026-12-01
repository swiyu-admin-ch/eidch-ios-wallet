import FactoryKit
import Foundation
import Spyable

// MARK: - ValidatePinCodeRuleUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ValidatePinCodeRuleUseCaseProtocol {
  func callAsFunction(_ pinCode: String) throws
}

// MARK: - ValidatePinCodeRuleUseCase

struct ValidatePinCodeRuleUseCase: ValidatePinCodeRuleUseCaseProtocol {

  func callAsFunction(_ pinCode: String) throws {
    let pinCode = pinCode.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !pinCode.isEmpty else { throw PinCodeError.empty }
    guard pinCode.count >= pinCodeMinimumSize else { throw PinCodeError.tooShort }
    guard pinCode.count <= pinCodeMaximumSize else { throw PinCodeError.tooLong }
  }

  @Injected(\.pinCodeMinimumSize) private var pinCodeMinimumSize: Int
  @Injected(\.pinCodeMaximumSize) private var pinCodeMaximumSize: Int

}
