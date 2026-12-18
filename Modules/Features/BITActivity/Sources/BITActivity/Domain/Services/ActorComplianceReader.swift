import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ActorComplianceReaderProtocol: Sendable {
  func callAsFunction(statement: Data?, actorDid: String) throws -> ActivityActorCompliance
}
