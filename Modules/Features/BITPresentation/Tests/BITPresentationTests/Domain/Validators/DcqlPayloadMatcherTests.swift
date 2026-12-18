import BITClaimsPathPointer
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnyCredentialFormat
@testable import BITOpenID
@testable import BITPresentation
@testable import BITSdJWT

@Suite(.container)
struct DcqlPayloadMatcherTests {

  // MARK: Lifecycle

  init() {
    let credential = AnyCredentialSpy()
    credential.getPresentingPathsForClosure = { $0 }
    let createAnyCredentialUseCase = CreateAnyCredentialUseCaseProtocolSpy()
    createAnyCredentialUseCase.executeFromFormatReturnValue = credential
    Container.shared.createAnyCredentialUseCase.register { createAnyCredentialUseCase }
    self.createAnyCredentialUseCase = createAnyCredentialUseCase
  }

  // MARK: Internal

  @Test
  func matches_payloadWithTheRequestedClaims_returnsTheirPaths() async throws {
    let matches = try await DcqlPayloadMatcher().matches(
      of: #require(AuthorizationRequestJWS.Mock.sampleProximityDcApi.payload.dcqlQuery).query,
      in: [Self.payload: .vcSdJwt])

    #expect(matches.map(\.payload) == [Self.payload])
    #expect(matches.first?.credentialQueryId == "pid")
    #expect(Set(matches.first?.requestedPaths ?? []) == [[.string("firstName")], [.string("lastName")]])
    #expect(Set(matches.first?.presentingPaths ?? []) == [[.string("firstName")], [.string("lastName")]])
    #expect(createAnyCredentialUseCase.executeFromFormatReceivedArguments?.format == .vcSdJwt)
  }

  @Test
  func matches_payloadOfAnotherType_returnsNothing() async throws {
    let matches = try await DcqlPayloadMatcher().matches(
      of: #require(AuthorizationRequestJWS.Mock.sampleWithoutVerifiedQuery.payload.dcqlQuery).query,
      in: [Self.payload: .vcSdJwt])

    #expect(matches.isEmpty)
    #expect(createAnyCredentialUseCase.executeFromFormatCalled == false)
  }

  // MARK: Private

  private static let payload = String(decoding: VcSdJWS.Mock.sampleLegacyTypeData, as: UTF8.self)

  private let createAnyCredentialUseCase: CreateAnyCredentialUseCaseProtocolSpy
}
