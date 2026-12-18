import BITClaimsPathPointer
import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol PresentedClaimsResolverProtocol: Sendable {
  func callAsFunction(requestObject: Data, batchItemId: UUID) async throws -> [ClaimsPathPointer]
}
