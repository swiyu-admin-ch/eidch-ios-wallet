import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ActivityActorDisplayRendererProtocol: Sendable {
  func issuerDisplays(batchId: UUID) async throws -> [ActivityActorDisplay]
  func verifierDisplays(requestObject: Data) async throws -> [ActivityActorDisplay]
}
