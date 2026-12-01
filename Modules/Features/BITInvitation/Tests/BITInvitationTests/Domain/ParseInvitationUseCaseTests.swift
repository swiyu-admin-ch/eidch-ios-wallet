// swiftlint:disable force_unwrapping
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCore
@testable import BITInvitation
@testable import BITOpenID
@testable import BITTestingCore

@Suite(.container) @MainActor
struct ParseInvitationUseCaseTests {

  // MARK: Lifecycle

  init() {
    Container.shared.reset()
    let validator = CredentialOfferInvitationUrlValidatorProtocolSpy()
    let createCredentialOfferUseCase = CreateCredentialOfferUseCaseProtocolSpy()
    createCredentialOfferUseCase.callAsFunctionUrlReturnValue = CredentialOffer.Mock.sample
    self.validator = validator
    self.createCredentialOfferUseCase = createCredentialOfferUseCase

    Container.shared.credentialOfferInvitationUrlValidator.register { validator }
    Container.shared.createCredentialOfferUseCase.register { createCredentialOfferUseCase }
    Container.shared.credentialOfferSchemes.register { ["openid-credential-offer", "swiyu"] }
    Container.shared.presentationSchemes.register { ["openid4vp", "swiyu-verify"] }
    Container.shared.isProximityEnabled.register { true }
  }

  // MARK: Internal

  @Test(arguments: ["openid-credential-offer://bit.com", "swiyu://bit.com"])
  func callAsFunction_credentialOffer_returnsOffer(urlString: String) throws {
    let url = try #require(URL(string: urlString))

    let invitation = try ParseInvitationUseCase()(url: url)

    guard case .credentialOffer(let offer) = invitation else {
      Issue.record("Expected credential offer")
      return
    }
    #expect(offer == CredentialOffer.Mock.sample)
    #expect(validator.validateReceivedUrl == url)
    #expect(createCredentialOfferUseCase.callAsFunctionUrlReceivedUrl == url)
  }

  @Test
  func callAsFunction_invalidOfferUrl_throwsWithoutDecoding() {
    validator.validateThrowableError = TestingError.error

    #expect(throws: TestingError.error) {
      _ = try ParseInvitationUseCase()(url: Self.offerURL)
    }
    #expect(!createCredentialOfferUseCase.callAsFunctionUrlCalled)
  }

  @Test
  func callAsFunction_undecodableOffer_throws() {
    createCredentialOfferUseCase.callAsFunctionUrlThrowableError = TestingError.error

    #expect(throws: TestingError.error) {
      _ = try ParseInvitationUseCase()(url: Self.offerURL)
    }
  }

  @Test(arguments: ["https://example.com", "openid4vp://example.com", "swiyu-verify://example.com"])
  func callAsFunction_presentation_returnsPresentation(urlString: String) throws {
    let url = try #require(URL(string: urlString))

    let invitation = try ParseInvitationUseCase()(url: url)

    guard case .presentation = invitation else {
      Issue.record("Expected presentation")
      return
    }
    #expect(!validator.validateCalled)
  }

  @Test
  func callAsFunction_proximityEnabled_returnsProximityEngagement() throws {
    let invitation = try ParseInvitationUseCase()(url: Self.proximityURL)

    guard case .proximityEngagement = invitation else {
      Issue.record("Expected proximity engagement")
      return
    }
  }

  @Test
  func callAsFunction_proximityDisabled_throwsWrongScheme() {
    Container.shared.isProximityEnabled.register { false }

    #expect(throws: ProcessInvitationUseCaseError.wrongScheme) {
      _ = try ParseInvitationUseCase()(url: Self.proximityURL)
    }
  }

  @Test(
    arguments: [
      "swiyu-sandbox://example.com",
      "swiyu-verify-sandbox://example.com",
      "test://example.com",
      "http://example.com",
      "example.com",
    ])
  func callAsFunction_unsupportedScheme_throwsWrongScheme(urlString: String) throws {
    let url = try #require(URL(string: urlString))

    #expect(throws: ProcessInvitationUseCaseError.wrongScheme) {
      _ = try ParseInvitationUseCase()(url: url)
    }
    #expect(!validator.validateCalled)
    #expect(!createCredentialOfferUseCase.callAsFunctionUrlCalled)
  }

  // MARK: Private

  private static let offerURL = URL(string: "openid-credential-offer://url")!
  private static let proximityURL = URL(string: "mdoc://url")!

  private let validator: CredentialOfferInvitationUrlValidatorProtocolSpy
  private let createCredentialOfferUseCase: CreateCredentialOfferUseCaseProtocolSpy
}
