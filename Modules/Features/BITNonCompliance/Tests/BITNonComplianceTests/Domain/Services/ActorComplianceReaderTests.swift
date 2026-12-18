import BITCrypto
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity
@testable import BITNonCompliance

@Suite(.container)
struct ActorComplianceReaderTests {

  // MARK: Internal

  @Test
  func listedActor_isNotCompliantWithItsReasons() throws {
    let compliance = try reader(statement: Self.statement, actorDid: Self.listedDid)

    #expect(compliance == ActivityActorCompliance(status: .notCompliant, reasons: [
      NonComplianceReasonDisplay(locale: "de", reason: "Grund DE"),
      NonComplianceReasonDisplay(locale: "en", reason: "reason EN"),
    ]))
  }

  @Test
  func listedActorWithoutReason_isNotCompliantWithoutReasons() throws {
    let compliance = try reader(statement: Self.statement, actorDid: Self.listedWithoutReasonDid)

    #expect(compliance == ActivityActorCompliance(status: .notCompliant, reasons: []))
  }

  @Test
  func unlistedActor_isCompliant() throws {
    let compliance = try reader(statement: Self.statement, actorDid: "did:example:other")

    #expect(compliance == ActivityActorCompliance(status: .compliant, reasons: []))
  }

  @Test
  func noStatement_isNotCompliantWithoutReasons() throws {
    let compliance = try reader(statement: nil, actorDid: Self.listedDid)

    #expect(compliance == ActivityActorCompliance(status: .notCompliant, reasons: []))
  }

  @Test
  func invalidStatement_throws() {
    #expect(throws: (any Error).self) {
      try reader(statement: Data("not a statement".utf8), actorDid: Self.listedDid)
    }
  }

  // MARK: Private

  private static let listedDid = "did:example:verifier1"
  private static let listedWithoutReasonDid = "did:example:verifier2"

  private static var statement: Data {
    let header = #"{"alg":"ES256","typ":"swiyu-non-compliance-trust-list-statement+jwt"}"#
    let payload = """
    {"sub":"did:example:trust","jti":"jti","iat":1742453211,"exp":2209014000,\
    "status":{"status_list":{"uri":"status_list_uri","idx":30}},\
    "non_compliant_actors":[\
    {"actor":"\(listedDid)","reason#en":"reason EN","reason#de":"Grund DE"},\
    {"actor":"\(listedWithoutReasonDid)"}]}
    """
    return Data([header, payload, "signature"].map { Data($0.utf8).base64URLEncodedString() }.joined(separator: ".").utf8)
  }

  private let reader = ActorComplianceReader()
}
