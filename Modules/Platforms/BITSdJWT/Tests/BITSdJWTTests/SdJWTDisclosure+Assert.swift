import Foundation
import XCTest
@testable import BITClaimsPathPointer
@testable import BITSdJWT

extension [SdJWTDisclosure] {
  func assertContains(_ path: ClaimsPathPointer, disclosedPaths: [ClaimsPathPointer]? = nil, rawDisclosure: String) {
    let disclosure = first { $0.disclosure == rawDisclosure }
    XCTAssertEqual(disclosure?.path, path)
    XCTAssertEqual(Set(disclosure?.disclosedPaths ?? []), Set(disclosedPaths ?? [path]))
  }
}
