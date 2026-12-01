import BITCore
import Foundation
import Moya
import Testing
@testable import BITOpenID

struct TrustStatementEndpointTests {

  @Test
  func protectedIssuanceTrustListStatement() throws {
    let baseUrl = "https://example.com"
    let url = try #require(URL(string: baseUrl))

    let endpoint = URL(target: TrustStatementEndpoint.protectedIssuanceTrustList(url: url))

    #expect(endpoint.absoluteString == "\(baseUrl)/api/v2/protected-issuance-trust-list")
  }
}
