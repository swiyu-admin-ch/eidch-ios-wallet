import Foundation
import Testing
@testable import BITOpenID

struct PresentationResponseTests {

  // MARK: Internal

  @Test
  func decode_withInvitationRedirect_throwsInvalidRedirectUri() {
    for url in [
      "openid-credential-offer://offer",
      "openid4vp://presentation",
      "swiyu-sandbox://offer",
      "swiyu-verify-sandbox://presentation",
      "mdoc:engagement",
      "swiyu://offer",
      "swiyu-verify://presentation",
    ] {
      #expect(throws: PresentationResponseValidationError.invalidRedirectUri) {
        try decode(redirectUri: url)
      }
    }
  }

  @Test
  func decode_withHttpsRedirect_returnsRedirectUri() throws {
    let url = "https://verifier.example/callback"

    let response = try decode(redirectUri: url)

    #expect(response.redirectUri?.absoluteString == url)
  }

  // MARK: Private

  private func decode(redirectUri: String) throws -> PresentationResponse {
    let data = try JSONSerialization.data(withJSONObject: ["redirect_uri": redirectUri])
    return try JSONDecoder().decode(PresentationResponse.self, from: data)
  }
}
