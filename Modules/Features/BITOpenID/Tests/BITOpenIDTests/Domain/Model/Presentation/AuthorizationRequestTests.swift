import BITSwiyuSharedKMP
import Foundation
import Testing
@testable import BITCore
@testable import BITOpenID
@testable import BITTestingCore

// MARK: - AuthorizationRequestTests

struct AuthorizationRequestTests {

  // MARK: Internal

  struct ValidationCase: Sendable {
    let data: Data
    let expected: AuthorizationRequestDecodingError
  }

  @Test
  func decodingAuthorizationRequest() throws {
    let data = AuthorizationRequestJWS.Mock.sampleData

    let authorizationRequest = try decoder.decode(AuthorizationRequest.self, from: data)

    #expect(authorizationRequest.dcqlQuery.credentials?.count == 1)
    #expect(authorizationRequest.identityTrustStatement?.payload.entityNames.getAllDisplays().count == 3)
    #expect(authorizationRequest.verificationQueryPublicStatement != nil)
    #expect(authorizationRequest.scope == "com.example.credential_presentation")
    #expect(authorizationRequest.protectedVerificationAuthorizationTrustStatement == nil)
  }

  @Test
  func decodingAuthorizationRequestWithoutVerifiedQuery() throws {
    let data = AuthorizationRequestJWS.Mock.sampleWithoutVerifiedQueryData

    let authorizationRequest = try decoder.decode(AuthorizationRequest.self, from: data)

    #expect(authorizationRequest.dcqlQuery.credentials?.count == 1)
    #expect(authorizationRequest.responseUri != nil)
    #expect(authorizationRequest.clientMetadata != nil)
    #expect(authorizationRequest.clientMetadata?.clientName != nil)
    #expect(authorizationRequest.clientMetadata?.logoUri != nil)
  }

  @Test
  func decodingAuthorizationRequestWithVerifiedAndUnverifiedQueryWithoutScope() throws {
    let data = AuthorizationRequestJWS.Mock.verifiedAndUnverifiedQueryWithoutScope

    let authorizationRequest = try decoder.decode(AuthorizationRequest.self, from: data)

    #expect(authorizationRequest.dcqlQuery.credentials?.count == 1)
    #expect(authorizationRequest.verificationQueryPublicStatement == nil)
    #expect(authorizationRequest.scope == nil)
    #expect(authorizationRequest.responseUri != nil)
    #expect(authorizationRequest.clientMetadata != nil)
    #expect(authorizationRequest.clientMetadata?.clientName != nil)
    #expect(authorizationRequest.clientMetadata?.logoUri != nil)
  }

  @Test
  func decodingAuthorizationRequestWithProtectedClaims() throws {
    let data = AuthorizationRequestJWS.Mock.sampleWithProtectedClaimsData

    let authorizationRequest = try decoder.decode(AuthorizationRequest.self, from: data)

    #expect(authorizationRequest.protectedVerificationAuthorizationTrustStatement != nil)
  }

  @Test
  func decodingRequestObjectWithMultipleTrustStatements() throws {
    let data = AuthorizationRequestJWS.Mock.duplicateTrustStatements

    let authorizationRequest = try decoder.decode(AuthorizationRequest.self, from: data)

    #expect(authorizationRequest.protectedVerificationAuthorizationTrustStatement != nil)
    #expect(authorizationRequest.verificationQueryPublicStatement != nil)
  }

  @Test
  func decodingVcSdJwtAuthorizationRequestWithUnsupportedClientMetadata() throws {
    let data = AuthorizationRequestJWS.Mock.unsupportedClientMetadata
    let authorizationRequest = try decoder.decode(AuthorizationRequest.self, from: data)

    #expect(authorizationRequest.dcqlQuery.credentials?.count == 1)
    #expect(authorizationRequest.responseUri != nil)
    #expect(authorizationRequest.clientMetadata != nil)
    #expect(authorizationRequest.clientMetadata?.clientName == nil)
    #expect(authorizationRequest.clientMetadata?.logoUri == nil)
  }

  @Test
  func decodingAuthorizationRequestWithoutClientMetadata() throws {
    let data = AuthorizationRequestJWS.Mock.withoutClientMetadataData
    let authorizationRequest = try decoder.decode(AuthorizationRequest.self, from: data)

    #expect(authorizationRequest.dcqlQuery.credentials?.count == 1)
    #expect(authorizationRequest.responseUri != nil)
    #expect(authorizationRequest.clientMetadata == nil)
  }

  @Test(arguments: [
    AuthorizationRequestJWS.Mock.clientIdNotADidData,
    AuthorizationRequestJWS.Mock.unsupportedClientIdData,
  ])
  func decodingAuthorizationRequestWithInvalidClientId_throws(data: Data) {
    #expect(throws: ClientIdentifierError.invalidClientId) {
      _ = try decoder.decode(AuthorizationRequest.self, from: data)
    }
  }

  @Test
  func decodingAuthorizationRequestWithoutNonce_throws() {
    let data = AuthorizationRequestJWS.Mock.missingNonce

    #expect(throws: DecodingError.self) {
      _ = try decoder.decode(AuthorizationRequest.self, from: data)
    }
  }

  @Test
  func decodingAuthorizationRequestWithExpectedOrigins() {
    let authorizationRequest = AuthorizationRequestJWS.Mock.sampleProximityDcApiJWT.payload

    #expect(authorizationRequest.expectedOrigins == ["iso18013-5://test"])
    #expect(authorizationRequest.identityTrustStatement == nil)
    #expect(authorizationRequest.protectedVerificationAuthorizationTrustStatement == nil)
    #expect(authorizationRequest.verificationQueryPublicStatement == nil)
  }

  @Test
  func decodingAuthorizationRequestWithoutExpectedOrigins() throws {
    let data = AuthorizationRequestJWS.Mock.sampleData

    let authorizationRequest = try decoder.decode(AuthorizationRequest.self, from: data)

    #expect(authorizationRequest.expectedOrigins == nil)
  }

  @Test
  func getPreferredDisplay_multipleLanguages_returnsFirstValidLanguage() {
    let authorizationRequest = AuthorizationRequestJWS.Mock.sample.payload
    let languages: [UserLanguageCode] = ["cz", "de", "en"]

    let clientName = authorizationRequest.clientMetadata?
      .clientName?
      .getPreferredDisplay(considering: languages)

    #expect(clientName == "DE Verifier")
  }

  @Test
  func getPreferredDisplay_noLanguages_returnsFallback() {
    let authorizationRequest = AuthorizationRequestJWS.Mock.sample.payload

    let clientName = authorizationRequest.clientMetadata?
      .clientName?
      .getPreferredDisplay(considering: [])

    #expect(clientName == "Verifier")
  }

  @Test(arguments: [
    ValidationCase(
      data: AuthorizationRequestJWS.Mock.missingDcqlQueryAndScopeData,
      expected: .missingDcqlQuery),
    ValidationCase(
      data: AuthorizationRequestJWS.Mock.dcqlQueryAndScopeData,
      expected: .verifiedAndNotVerifiedQueryPresent),
    ValidationCase(
      data: AuthorizationRequestJWS.Mock.missingVqPS,
      expected: .missingVQPS),
    ValidationCase(
      data: AuthorizationRequestJWS.Mock.queryScopeMismatch,
      expected: .noQueryFoundOnVQPS),
  ])
  func validate_knownValidationErrors(testCase: ValidationCase) {
    #expect(throws: testCase.expected) {
      _ = try decoder.decode(AuthorizationRequest.self, from: testCase.data)
    }
  }

  // MARK: Private

  private let decoder = JSONDecoder()
}
