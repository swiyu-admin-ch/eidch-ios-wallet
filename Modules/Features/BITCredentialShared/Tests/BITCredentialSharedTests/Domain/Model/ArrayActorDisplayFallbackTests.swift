import Foundation
import Testing
@testable import BITCredentialShared

struct ArrayActorDisplayFallbackTests {

  // MARK: Internal

  @Test
  func findActorDisplay_userLanguageMatches_returnsUserLanguageDisplay() {
    let display = Self.displays.findActorDisplayWithFallback(preferredUserLocales: ["fr-CH"])

    #expect(display?.locale == "fr-CH")
  }

  @Test
  func findActorDisplay_userRegionDiffers_returnsSameLanguageDisplay() {
    let display = Self.displays.findActorDisplayWithFallback(preferredUserLocales: ["en-US"])

    #expect(display?.locale == "en-CH")
  }

  @Test
  func findActorDisplay_noUserLanguageMatch_returnsIssuerDefaultDisplay() {
    let display = Self.displays.findActorDisplayWithFallback(preferredUserLocales: ["de-CH"])

    #expect(display?.locale == "")
    #expect(display?.name == "default issuer name")
  }

  @Test
  func findActorDisplay_laterUserLanguageMatches_prefersItOverIssuerDefault() {
    let display = Self.displays.findActorDisplayWithFallback(preferredUserLocales: ["rm-CH", "it-CH"])

    #expect(display?.locale == "it-CH")
  }

  @Test
  func findActorDisplay_noUserLanguageMatchAndNoIssuerDefault_usesExistingFallback() {
    let displays = Self.displays.filter { $0.locale == "en-CH" }

    let display = displays.findActorDisplayWithFallback(preferredUserLocales: ["de-CH"])

    #expect(display?.locale == "en-CH")
  }

  @Test
  func findActorDisplay_noDisplays_returnsNil() {
    let display = [CredentialIssuerDisplay]().findActorDisplayWithFallback(preferredUserLocales: ["de-CH"])

    #expect(display == nil)
  }

  // MARK: Private

  private static let displays = [
    CredentialIssuerDisplay(locale: "", name: "default issuer name", image: nil),
    CredentialIssuerDisplay(locale: "en-CH", name: "en-CH issuer name", image: nil),
    CredentialIssuerDisplay(locale: "fr-CH", name: "fr-CH issuer name", image: nil),
    CredentialIssuerDisplay(locale: "it-CH", name: "it-CH issuer name", image: nil),
  ]
}
