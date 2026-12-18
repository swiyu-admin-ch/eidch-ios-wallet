import BITClaimsPathPointer
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITEntities
@testable import BITJWT
@testable import BITOpenID
@testable import BITPresentation

@Suite(.container, .serialized)
struct PresentedClaimsResolverTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())

    let item = BatchItemEntity.Mock.create(payload: Data(Self.payload.utf8))
    itemId = item.id
    _ = try CredentialEntity.Mock.create(batches: [BatchEntity.Mock.create(format: .vcSdJwt, items: [item])])

    Container.shared.jwsDecoder.register { JWSDecoderMock(jwt: AuthorizationRequestJWS.Mock.sample.payload) }
    let payloadMatcher = DcqlPayloadMatcherProtocolSpy()
    Container.shared.dcqlPayloadMatcher.register { payloadMatcher }
    self.payloadMatcher = payloadMatcher
  }

  // MARK: Internal

  @Test
  func matchingRequest_returnsThePresentedPaths() async throws {
    payloadMatcher.matchesOfInReturnValue = [
      DcqlPayloadMatch(payload: Self.payload, credentialQueryId: "pid", requestedPaths: [[.string("firstName")]], presentingPaths: [[.string("firstName")]]),
    ]

    let paths = try await PresentedClaimsResolver()(requestObject: Self.requestObject, batchItemId: itemId)

    #expect(paths == [[.string("firstName")]])
    #expect(payloadMatcher.matchesOfInReceivedArguments?.payloads == [Self.payload: .vcSdJwt])
  }

  @Test
  func requestThatDoesNotDecode_throws() async {
    Container.shared.jwsDecoder.register { JWSDecoderMock<AuthorizationRequestJWT>(throwingError: JWSDecoderError.invalidType) }

    await #expect(throws: JWSDecoderError.invalidType) {
      try await PresentedClaimsResolver()(requestObject: Self.requestObject, batchItemId: itemId)
    }
  }

  @Test
  func requestThatDoesNotMatch_throws() async {
    payloadMatcher.matchesOfInReturnValue = []

    await #expect(throws: PresentedClaimsResolverError.noMatch) {
      try await PresentedClaimsResolver()(requestObject: Self.requestObject, batchItemId: itemId)
    }
  }

  @Test
  func unknownItem_throws() async {
    await #expect(throws: PresentedClaimsResolverError.batchItemNotFound) {
      try await PresentedClaimsResolver()(requestObject: Self.requestObject, batchItemId: UUID())
    }
  }

  // MARK: Private

  private static let payload = "presented payload"
  private static let requestObject = Data("request object".utf8)

  private let realm: Realm
  private let itemId: UUID
  private let payloadMatcher: DcqlPayloadMatcherProtocolSpy
}
