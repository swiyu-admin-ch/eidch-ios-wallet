import BITCore
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITOpenID

@Suite(.container)
struct CredentialOfferInvitationUrlValidatorTests {

  // MARK: Lifecycle

  init() {
    Container.shared.credentialOfferSchemes.register { ["openid-credential-offer", "swiyu"] }
  }

  // MARK: Internal

  @Test
  func validate_validUrl_doesNotThrow() throws {
    let url = try #require(URL(string: "openid-credential-offer://example.com?credential_offer=someValue"))

    try validator.validate(url)
  }

  @Test(arguments: ["http://example.com?credential_offer=someValue", "://example.com?credential_offer=someValue"])
  func validate_invalidOrMissingScheme_throwsError(urlString: String) throws {
    let url = try #require(URL(string: urlString))

    #expect(throws: CredentialOfferInvitationUrlValidationError.unexpectedScheme) {
      try validator.validate(url)
    }
  }

  @Test
  func validate_missingQueryParameters_throwsError() throws {
    let url = try #require(URL(string: "openid-credential-offer://example.com"))

    #expect(throws: CredentialOfferInvitationUrlValidationError.missingUrlParameters) {
      try validator.validate(url)
    }
  }

  @Test
  func validate_missingExpectedOfferParameter_throwsError() throws {
    let url = try #require(URL(string: "openid-credential-offer://example.com?not_an_expected_offer=someValue"))

    #expect(throws: CredentialOfferInvitationUrlValidationError.missingExpectedOfferParameter) {
      try validator.validate(url)
    }
  }

  // MARK: Private

  private let validator = CredentialOfferInvitationUrlValidator()
}
