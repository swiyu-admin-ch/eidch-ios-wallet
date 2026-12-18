import BITClaimsPathPointer
import Foundation

struct DcqlPayloadMatch: Equatable, Sendable {
  let payload: String
  let credentialQueryId: String
  let requestedPaths: [ClaimsPathPointer]
  let presentingPaths: [ClaimsPathPointer]
}
