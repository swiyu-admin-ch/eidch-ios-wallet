import BITAnyCredentialFormat
import Foundation
import Spyable

// MARK: - AnyStatusCheckValidatorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AnyStatusCheckValidatorProtocol: Sendable {
  func validate(_ anyStatus: any AnyStatus, issuer: String) async -> VcStatus
  func validate(statuses: [any AnyStatus], issuer: String) async -> [VcStatus]
}
