// swiftlint:disable force_unwrapping
import XCTest
@testable import BITCredential
@testable import BITOpenID
@testable import BITPresentation

final class AuthorizationRequestContextTests: XCTestCase {

  func testHasVerifiedQuery_withVqPS_returnsTrue() {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSample

    let result = context.hasVerifiedQuery

    XCTAssertTrue(result)
  }

  func testHasVerifiedQuery_noVqPS_returnsFalse() {
    let context = AuthorizationRequestContext.Mock.vcSdJwtWithoutVerifiedQuery

    let result = context.hasVerifiedQuery

    XCTAssertFalse(result)
  }

  func testGetVerifierDisplay_trustedOneLanguage_returnsTrustedNameAndMetadataLogo() throws {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSample

    let display = context.getPreferredVerifierDisplay(considering: ["en"])

    XCTAssertEqual(try String(data: XCTUnwrap(display.logo), encoding: .utf8), "EN_logoUri")
    XCTAssertEqual(display.name, "entityName en-US")
  }

  func testGetVerifierDisplay_trustedMultipleLanguage_returnsTrustedNameAndMetadataLogo() throws {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSample

    let display = context.getPreferredVerifierDisplay(considering: ["de", "en"])

    XCTAssertEqual(try String(data: XCTUnwrap(display.logo), encoding: .utf8), "DE_logoUri")
    XCTAssertEqual(display.name, "entityName de-CH")
  }

  func testGetVerifierDisplay_trustedNoLanguage_returnsKeyAndMetadataLogo() throws {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSample

    let display = context.getPreferredVerifierDisplay(considering: [])

    XCTAssertEqual(try String(data: XCTUnwrap(display.logo), encoding: .utf8), "logoUri")
    XCTAssertEqual(display.name, "entityName")
  }

  func testGetVerifierDisplay_proximityOneLanguage_returnsMetadataNameAndLogo() throws {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSampleProximity

    let display = context.getPreferredVerifierDisplay(considering: ["en"])

    XCTAssertEqual(try String(data: XCTUnwrap(display.logo), encoding: .utf8), "EN_logoUri")
    XCTAssertEqual(display.name, "EN Verifier")
  }

  func testGetVerifierDisplay_proximityMultipleLanguage_returnsMetadataNameAndLogo() throws {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSampleProximity

    let display = context.getPreferredVerifierDisplay(considering: ["de", "en"])

    XCTAssertEqual(try String(data: XCTUnwrap(display.logo), encoding: .utf8), "DE_logoUri")
    XCTAssertEqual(display.name, "DE Verifier")
  }

  func testGetVerifierDisplay_proximityNoLanguage_returnsMetadataNameAndLogo() throws {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSampleProximity

    let display = context.getPreferredVerifierDisplay(considering: [])

    XCTAssertEqual(try String(data: XCTUnwrap(display.logo), encoding: .utf8), "logoUri")
    XCTAssertEqual(display.name, "Verifier")
  }

  func testVerifierDisplays_trustStatement_returnsAllLocalizedDisplays() throws {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSample

    let displays = context.verifierDisplays
    XCTAssertEqual(displays.count, 5)

    let display1 = try XCTUnwrap(displays.first { $0.locale == "de" })
    XCTAssertEqual(display1.name, "entityName de-CH")
    XCTAssertEqual(try String(data: XCTUnwrap(display1.logo), encoding: .utf8), "DE_logoUri")

    let display2 = try XCTUnwrap(displays.first { $0.locale == "de-CH" })
    XCTAssertEqual(display2.name, "entityName de-CH")
    XCTAssertEqual(try String(data: XCTUnwrap(display2.logo), encoding: .utf8), "DE_logoUri")

    let display3 = try XCTUnwrap(displays.first { $0.locale == "en" })
    XCTAssertEqual(display3.name, "entityName en-US")
    XCTAssertEqual(try String(data: XCTUnwrap(display3.logo), encoding: .utf8), "EN_logoUri")

    let display4 = try XCTUnwrap(displays.first { $0.locale == "en-US" })
    XCTAssertEqual(display4.name, "entityName en-US")
    XCTAssertEqual(try String(data: XCTUnwrap(display4.logo), encoding: .utf8), "EN_logoUri")

    let display5 = try XCTUnwrap(displays.first { $0.locale == "" })
    XCTAssertEqual(display5.name, "entityName")
    XCTAssertEqual(try String(data: XCTUnwrap(display5.logo), encoding: .utf8), "logoUri")
  }

  func testIsCheckApp_verifierAttestationClientId_returnsTrue() {
    let context = AuthorizationRequestContext(authorizationRequestJWS: .Mock.verifierAttestationPrefix, compatibleCredentials: [], transport: .proximity)

    let result = context.isCheckApp

    XCTAssertTrue(result)
  }

  func testIsCheckApp_decentralizedIdentifierClientIdOverProximity_returnsFalse() {
    let context = AuthorizationRequestContext(authorizationRequestJWS: .Mock.clientIdDIDPrefix, compatibleCredentials: [], transport: .proximity)

    let result = context.isCheckApp

    XCTAssertFalse(result)
  }

  func testIsCheckApp_decentralizedIdentifierClientIdOverNetwork_returnsFalse() {
    let context = AuthorizationRequestContext(authorizationRequestJWS: .Mock.clientIdDIDPrefix, compatibleCredentials: [], transport: .network)

    let result = context.isCheckApp

    XCTAssertFalse(result)
  }

  // MARK: Private
}
