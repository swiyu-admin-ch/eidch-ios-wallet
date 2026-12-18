import BITClaimsPathPointer
import Foundation

// MARK: - SdJWTDisclosure

public struct SdJWTDisclosure: Equatable, Hashable {

  public let path: ClaimsPathPointer
  public let disclosedPaths: [ClaimsPathPointer]
  public let disclosure: String
}
