import BITAnyCredentialFormat
import Foundation
import Spyable

// MARK: - AnyStatusCheckValidatorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AnyStatusCheckValidatorProtocol: Sendable {
  func validate(_ anyStatus: any AnyStatus, issuer: String) async -> VcStatus
}
