import FactoryKit
import Foundation
import Testing
@testable import BITAppInfo

@Suite(.container)
struct SwissProfileTests {

  @Test(arguments: SwissProfile.Status.Kind.allCases)
  func encodingAndDecoding_noAttemptInterval_roundTripsStatusAndInterval(kind: SwissProfile.Status.Kind) throws {
    let original = SwissProfile(type: .verifiableCredential, version: "1.0", status: SwissProfile.Status(kind: kind))

    let data = try JSONEncoder().encode(original)
    let decoded = try JSONDecoder().decode(SwissProfile.self, from: data)

    #expect(decoded.type == original.type)
    #expect(decoded.version == original.version)
    #expect(decoded.status.kind == original.status.kind)
    #expect(decoded.status.renewalAttemptInterval == nil)
  }

  @Test(arguments: SwissProfile.Status.Kind.allCases)
  func encodingAndDecoding_attemptIntervalAndIsVcMigrationTestingDisabled_roundTripsStatusAndInterval(kind: SwissProfile.Status.Kind) throws {
    let original = SwissProfile(type: .verifiableCredential, version: "1.0", status: SwissProfile.Status(kind: kind, renewalAttemptInterval: 1))

    let data = try JSONEncoder().encode(original)
    let decoded = try JSONDecoder().decode(SwissProfile.self, from: data)

    #expect(decoded.status.kind == original.status.kind)
    #expect(decoded.status.renewalAttemptInterval == 1)
  }

  @Test(arguments: SwissProfile.Status.Kind.allCases)
  func encodingAndDecoding_attemptIntervalAndIsVcMigrationTestingEnabled_roundTripsStatusAndInterval(kind: SwissProfile.Status.Kind) throws {
    Container.shared.isVcMigrationTestingEnabled.register { true }
    let original = SwissProfile(type: .verifiableCredential, version: "1.0", status: SwissProfile.Status(kind: kind, renewalAttemptInterval: 1))

    let data = try JSONEncoder().encode(original)
    let decoded = try JSONDecoder().decode(SwissProfile.self, from: data)

    #expect(decoded.status.kind == original.status.kind)
    #expect(decoded.status.renewalAttemptInterval == 1)
  }
}
