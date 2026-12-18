import BITActivity
import BITJWT
import FactoryKit
import Foundation

struct ActorComplianceReader: ActorComplianceReaderProtocol {

  // MARK: Internal

  func callAsFunction(statement: Data?, actorDid: String) throws -> ActivityActorCompliance {
    guard let statement else {
      return ActivityActorCompliance(status: .notCompliant, reasons: [])
    }

    let nonCompliantActors = try jwsDecoder.decode(NonComplianceTrustListStatementJWT.self, from: statement).payload.nonCompliantActors
    guard let actor = nonCompliantActors.first(where: { $0.actor == actorDid }) else {
      return ActivityActorCompliance(status: .compliant, reasons: [])
    }

    let reasons = (actor.reason?.getAllDisplays() ?? [:])
      .sorted { $0.key < $1.key }
      .map { NonComplianceReasonDisplay(locale: $0.key, reason: $0.value) }
    return ActivityActorCompliance(status: .notCompliant, reasons: reasons)
  }

  // MARK: Private

  @Injected(\.jwsDecoder) private var jwsDecoder
}
