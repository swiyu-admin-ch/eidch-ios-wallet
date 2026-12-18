import BITClaimsPathPointer
import BITSwiyuShared
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCredentialShared
@testable import BITOpenID
@testable import BITPresentation

@Suite(.container)
struct DcqlCredentialMatcherTests {

  // MARK: Lifecycle

  init() {
    let payloadMatcher = DcqlPayloadMatcherProtocolSpy()
    Container.shared.dcqlPayloadMatcher.register { payloadMatcher }
    self.payloadMatcher = payloadMatcher
  }

  // MARK: Internal

  @Test
  func match_matchingPayload_returnsItsCredentialWithThePresentingPaths() async throws {
    let credential = VerifiableCredential.Mock.sample
    let payload = try #require(credential.presentableBundleItem.flatMap { String(data: $0.payload, encoding: .utf8) })
    payloadMatcher.matchesOfInReturnValue = [
      DcqlPayloadMatch(payload: payload, credentialQueryId: "pid", requestedPaths: [[.string("firstName")]], presentingPaths: [[.string("firstName")]]),
    ]

    let compatibleCredentials = try await DcqlCredentialMatcher().match(credentials: [credential], with: Self.dcqlQuery)

    #expect(compatibleCredentials.map(\.id) == [credential.id])
    #expect(compatibleCredentials.first?.presentingPaths == [[.string("firstName")]])
    #expect(compatibleCredentials.first?.dcqlQueryId == "pid")
    #expect(payloadMatcher.matchesOfInReceivedArguments?.payloads == [payload: .vcSdJwt])
  }

  @Test
  func match_noMatchingPayload_returnsNothing() async throws {
    payloadMatcher.matchesOfInReturnValue = []

    let compatibleCredentials = try await DcqlCredentialMatcher().match(credentials: [VerifiableCredential.Mock.sample], with: Self.dcqlQuery)

    #expect(compatibleCredentials.isEmpty)
  }

  // MARK: Private

  private static var dcqlQuery: KMP.DcqlQuery {
    get throws {
      try #require(AuthorizationRequestJWS.Mock.sampleWithoutVerifiedQuery.payload.dcqlQuery).query
    }
  }

  private let payloadMatcher: DcqlPayloadMatcherProtocolSpy
}
