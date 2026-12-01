import Foundation
import Testing
@testable import BITOpenID

struct CreateCredentialOfferUseCaseTests {

  // MARK: Internal

  @Test
  func callAsFunction_validOpenIdUrl_returnsOffer() throws {
    let url = try #require(URL(string: "openid-credential-offer://?credential_offer=%7B%22credential_issuer%22%3A+%22https%3A%2F%2Fissuer.domain.ch%22%2C+%22credential_configuration_ids%22%3A+%5B%5D%2C+%22credential_configurations_ids%22%3A+%5B%22tergum_dummy_jwt%22%5D%2C+%22grants%22%3A+%7B%22urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Apre-authorized_code%22%3A+%7B%22pre-authorized_code%22%3A+%2262e98891-a8ae-4862-8884-d5bc0cc2ca81%22%2C+%22user_pin_required%22%3A+false%7D%7D%7D"))

    let offer = try useCase(url: url)

    #expect(offer.issuer.absoluteString == "https://issuer.domain.ch")
    #expect(offer.credentialConfigurationIds.isEmpty)
    #expect(offer.preAuthorizedCode == "62e98891-a8ae-4862-8884-d5bc0cc2ca81")
  }

  @Test
  func callAsFunction_validSwiyuUrl_returnsOffer() throws {
    let url = try #require(URL(string: "swiyu://?credential_offer=%7B%22credential_issuer%22%3A+%22https%3A%2F%2Fissuer.domain.ch%22%2C+%22credential_configuration_ids%22%3A+%5B%5D%2C+%22credential_configurations_ids%22%3A+%5B%22tergum_dummy_jwt%22%5D%2C+%22grants%22%3A+%7B%22urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Apre-authorized_code%22%3A+%7B%22pre-authorized_code%22%3A+%2262e98891-a8ae-4862-8884-d5bc0cc2ca81%22%2C+%22user_pin_required%22%3A+false%7D%7D%7D"))

    let offer = try useCase(url: url)

    #expect(offer.issuer.absoluteString == "https://issuer.domain.ch")
    #expect(offer.credentialConfigurationIds.isEmpty)
    #expect(offer.preAuthorizedCode == "62e98891-a8ae-4862-8884-d5bc0cc2ca81")
  }

  @Test
  func callAsFunction_offerWithoutTransactionCode_returnsOfferWithoutTransactionCode() throws {
    let url = try #require(URL(string: "openid-credential-offer://?credential_offer=%7B%22credential_issuer%22%3A+%22https%3A%2F%2Fissuer.domain.ch%22%2C+%22credential_configuration_ids%22%3A+%5B%5D%2C+%22credential_configurations_ids%22%3A+%5B%22tergum_dummy_jwt%22%5D%2C+%22grants%22%3A+%7B%22urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Apre-authorized_code%22%3A+%7B%22pre-authorized_code%22%3A+%2262e98891-a8ae-4862-8884-d5bc0cc2ca81%22%2C+%22user_pin_required%22%3A+false%7D%7D%7D"))

    let offer = try useCase(url: url)

    #expect(offer.transactionCode == nil)
  }

  @Test
  func callAsFunction_offerWithTransactionCode_returnsTransactionCodeWithReadableDescription() throws {
    let url = try #require(URL(string: "openid-credential-offer://?credential_offer=%7B%22credential_issuer%22%3A+%22https%3A%2F%2Fissuer.domain.ch%22%2C+%22credential_configuration_ids%22%3A+%5B%22sample-credential%22%5D%2C+%22grants%22%3A+%7B%22urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Apre-authorized_code%22%3A+%7B%22pre-authorized_code%22%3A+%2262e98891-a8ae-4862-8884-d5bc0cc2ca81%22%2C+%22tx_code%22%3A+%7B%22length%22%3A+6%2C+%22input_mode%22%3A+%22numeric%22%2C+%22description%22%3A+%22Please%20provide%20the%20one-time%20code%20that%20was%20sent%20via%20e-mail%22%7D%7D%7D%7D"))

    let offer = try useCase(url: url)

    #expect(offer.preAuthorizedCode == "62e98891-a8ae-4862-8884-d5bc0cc2ca81")
    #expect(offer.transactionCode == TransactionCode(
      length: 6,
      inputMode: .numeric,
      description: "Please provide the one-time code that was sent via e-mail"))
  }

  @Test
  func callAsFunction_offerWithEmptyTransactionCode_returnsNumericTransactionCodeWithoutConstraints() throws {
    let url = try #require(URL(string: "openid-credential-offer://?credential_offer=%7B%22credential_issuer%22%3A+%22https%3A%2F%2Fissuer.domain.ch%22%2C+%22credential_configuration_ids%22%3A+%5B%22sample-credential%22%5D%2C+%22grants%22%3A+%7B%22urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Apre-authorized_code%22%3A+%7B%22pre-authorized_code%22%3A+%2262e98891-a8ae-4862-8884-d5bc0cc2ca81%22%2C+%22tx_code%22%3A+%7B%7D%7D%7D%7D"))

    let offer = try useCase(url: url)

    #expect(offer.transactionCode == TransactionCode(length: nil, inputMode: .numeric, description: nil))
  }

  @Test
  func callAsFunction_offerWithUnknownTransactionCodeInputMode_returnsTextInputMode() throws {
    let url = try #require(URL(string: "openid-credential-offer://?credential_offer=%7B%22credential_issuer%22%3A+%22https%3A%2F%2Fissuer.domain.ch%22%2C+%22credential_configuration_ids%22%3A+%5B%22sample-credential%22%5D%2C+%22grants%22%3A+%7B%22urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Apre-authorized_code%22%3A+%7B%22pre-authorized_code%22%3A+%2262e98891-a8ae-4862-8884-d5bc0cc2ca81%22%2C+%22tx_code%22%3A+%7B%22input_mode%22%3A+%22alphanumeric%22%7D%7D%7D%7D"))

    let offer = try useCase(url: url)

    #expect(offer.transactionCode?.inputMode == .text)
  }

  @Test
  func callAsFunction_missingQueryParameters_throwsError() throws {
    let url = try #require(URL(string: "openid-credential-offer://example.com"))

    #expect(throws: CreateCredentialOfferUseCaseError.missingExpectedOfferParameter) {
      try useCase(url: url)
    }
  }

  @Test
  func callAsFunction_missingOfferParameter_throwsError() throws {
    let url = try #require(URL(string: "openid-credential-offer://example.com?not_an_expected_offer=someValue"))

    #expect(throws: CreateCredentialOfferUseCaseError.missingExpectedOfferParameter) {
      try useCase(url: url)
    }
  }

  // MARK: Private

  private let useCase = CreateCredentialOfferUseCase()
}
