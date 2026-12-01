import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol LocalAuthenticationPolicyValidatorProtocol: Sendable {
  func validatePolicy(_ policy: LocalAuthenticationPolicy, context: LAContextProtocol) throws -> Bool
}
