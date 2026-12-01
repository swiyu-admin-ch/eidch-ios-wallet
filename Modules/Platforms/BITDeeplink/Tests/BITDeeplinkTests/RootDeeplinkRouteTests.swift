import Foundation
import Testing
@testable import BITDeeplink

struct RootDeeplinkRouteTests {

  // MARK: Internal

  @Test
  func dispatch_matchesRoute() throws {
    let cases: [(String, RootDeeplinkRoute)] = [
      ("openid-credential-offer://?credential_offer=mock", .credentialOffer),
      ("swiyu://?credential_offer=mock", .credentialOffer),
      ("openid4vp://?request=mock", .presentation),
      ("swiyu-verify://?request=mock", .presentation),
    ]

    for (rawURL, expectedRoute) in cases {
      let url = try #require(URL(string: rawURL))

      #expect(try manager.dispatchFirst(url) == expectedRoute)
    }
  }

  @Test
  func dispatch_unsupportedScheme_throwsRouteNotFound() throws {
    for rawURL in ["https://example.com", "swiyu-sandbox://?credential_offer=mock", "swiyu-verify-sandbox://?request=mock"] {
      let url = try #require(URL(string: rawURL))

      #expect(throws: DeeplinkError.routeNotFound) {
        try manager.dispatchFirst(url)
      }
    }
  }

  // MARK: Private

  private let manager = DeeplinkManager(allowedRoutes: RootDeeplinkRoute.allCases)
}
