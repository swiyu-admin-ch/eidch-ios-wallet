import Foundation
import Testing
@testable import BITOpenID

struct DcqlQueryTests {

  // MARK: Internal

  @Test
  func matches_sameQueryWithReorderedKeys_returnsTrue() throws {
    let query = try decode(sample)
    let reordered = try decode(#"{"credentials":[{"format":"dc+sd-jwt","meta":{"vct_values":["pid"]},"id":"credential"}]}"#)

    #expect(query.matches(reordered))
  }

  @Test
  func matches_differentCredentialType_returnsFalse() throws {
    let query = try decode(sample)
    let different = try decode(#"{"credentials":[{"id":"credential","format":"dc+sd-jwt","meta":{"vct_values":["diploma"]}}]}"#)

    #expect(!query.matches(different))
  }

  // MARK: Private

  private let sample = #"{"credentials":[{"id":"credential","format":"dc+sd-jwt","meta":{"vct_values":["pid"]}}]}"#

  private func decode(_ json: String) throws -> DcqlQuery {
    try JSONDecoder().decode(DcqlQuery.self, from: Data(json.utf8))
  }
}
