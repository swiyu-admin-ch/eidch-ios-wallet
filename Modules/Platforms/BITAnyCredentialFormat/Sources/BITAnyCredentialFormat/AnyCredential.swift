import BITClaimsPathPointer
import BITCore
import Foundation
import Spyable

public typealias CredentialPayload = Data

// MARK: - AnyCredential

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AnyCredential: Sendable {
  var format: CredentialFormat { get }
  var raw: String { get }
  var issuer: String { get }
  var status: (any AnyStatus)? { get }
  var validFrom: Date? { get }
  var validUntil: Date? { get }
  var vcSchemaId: String { get }
  var swissProfileVersion: String? { get }

  func getClaimsJSON(_ claimSet: ClaimKind) -> JSON
  func getPresentingPaths(for paths: [ClaimsPathPointer]) -> [ClaimsPathPointer]
}
