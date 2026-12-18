import Foundation
import Testing
@testable import BITOpenID

struct AuthorizationRequestVerifierDisplayTests {

  @Test
  func verifierDisplays_trustedRequest_namesTheVerifierFromTheTrustStatement() {
    let displays = AuthorizationRequestJWS.Mock.sample.payload.verifierDisplays

    #expect(displays.map(\.locale) == ["", "de", "de-CH", "en", "en-US"])
    #expect(displays.map(\.name) == ["entityName", "entityName de-CH", "entityName de-CH", "entityName en-US", "entityName en-US"])
    #expect(displays.map { $0.logo.flatMap { String(data: $0, encoding: .utf8) } } == ["logoUri", "DE_logoUri", "DE_logoUri", "EN_logoUri", "EN_logoUri"])
  }

  @Test
  func verifierDisplays_proximityRequest_namesTheVerifierFromTheClientMetadata() throws {
    let displays = AuthorizationRequestJWS.Mock.sampleProximityDcApiJWT.payload.verifierDisplays

    let german = try #require(displays.first { $0.locale == "de" })
    #expect(german.name == "DE Verifier")
    #expect(german.logo.flatMap { String(data: $0, encoding: .utf8) } == "DE_logoUri")
  }

  @Test
  func preferredVerifierDisplay_trustedRequest_followsTheLocales() {
    let display = AuthorizationRequestJWS.Mock.sample.payload.preferredVerifierDisplay(considering: ["de", "en"])

    #expect(display.locale == nil)
    #expect(display.name == "entityName de-CH")
    #expect(display.logo.flatMap { String(data: $0, encoding: .utf8) } == "DE_logoUri")
  }

  @Test
  func preferredVerifierDisplay_noLocale_usesTheDefaults() {
    let display = AuthorizationRequestJWS.Mock.sampleProximityDcApiJWT.payload.preferredVerifierDisplay(considering: [])

    #expect(display.name == "Verifier")
    #expect(display.logo.flatMap { String(data: $0, encoding: .utf8) } == "logoUri")
  }
}
