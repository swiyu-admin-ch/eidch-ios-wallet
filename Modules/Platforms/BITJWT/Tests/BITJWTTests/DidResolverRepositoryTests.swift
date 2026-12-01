import BITNetworking
import DidResolver
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITJWT

@Suite(.serialized, .container)
struct DidResolverRepositoryTests {

  // MARK: Lifecycle

  init() {
    NetworkContainer.shared.reset()
    NetworkContainer.shared.stubClosure.register {
      { _ in .immediate }
    }
    Container.shared.didDocCache.reset()
    Container.shared.currentDate.register { Self.referenceDate }
    Container.shared.maxDidDocTimeToLive.register { Self.maxTimeToLive }
  }

  // MARK: Internal

  @Test
  func fetchDidDoc_whenDidLogIsValid_returnsResolvedDidDoc() async throws {
    let did = try Did(did: Did.Mock.identifier)
    mockDidLogResponse()

    let didDoc = try await repository.fetchDidDoc(for: did)

    #expect(didDoc.getId() == Did.Mock.identifier)
  }

  @Test
  func fetchDidDoc_whenCalledTwice_fetchesDidLogOnce() async throws {
    let did = try Did(did: Did.Mock.identifier)

    try await confirmation(expectedCount: 1) { fetchedDidLog in
      mockDidLogResponse(onFetch: fetchedDidLog)

      _ = try await repository.fetchDidDoc(for: did)
      _ = try await repository.fetchDidDoc(for: did)
    }
  }

  @Test
  func fetchDidDoc_whenDidDocTimeToLiveHasNotElapsed_fetchesDidLogOnce() async throws {
    let did = try Did(did: Did.Mock.identifier)

    try await confirmation(expectedCount: 1) { fetchedDidLog in
      mockDidLogResponse(onFetch: fetchedDidLog)

      _ = try await repository.fetchDidDoc(for: did)
      advanceTime(by: Self.maxTimeToLive - 1)
      _ = try await repository.fetchDidDoc(for: did)
    }
  }

  @Test
  func fetchDidDoc_whenDidDocTimeToLiveExceedsMaximum_fetchesDidLogAgainAfterMaximum() async throws {
    let did = try Did(did: Did.Mock.identifier)

    try await confirmation(expectedCount: 2) { fetchedDidLog in
      mockDidLogResponse(onFetch: fetchedDidLog)

      _ = try await repository.fetchDidDoc(for: did)
      advanceTime(by: Self.maxTimeToLive + 1)
      _ = try await repository.fetchDidDoc(for: did)
    }
  }

  @Test
  func fetchDidDoc_whenDidDocTimeToLiveIsBelowMaximum_fetchesDidLogAgainAfterDidDocTimeToLive() async throws {
    let did = try Did(did: Did.Mock.identifier)
    Container.shared.maxDidDocTimeToLive.register { Self.didLogTimeToLive * 2 }

    try await confirmation(expectedCount: 2) { fetchedDidLog in
      mockDidLogResponse(onFetch: fetchedDidLog)

      _ = try await repository.fetchDidDoc(for: did)
      advanceTime(by: Self.didLogTimeToLive + 1)
      _ = try await repository.fetchDidDoc(for: did)
    }
  }

  @Test
  func fetchDidDoc_whenNetworkFails_throwsNetworkError() async throws {
    let did = try Did(did: Did.Mock.identifier)
    NetworkContainer.shared.endpointClosure.register {
      .networkResponse(500, Data())
    }

    let error = await #expect(throws: NetworkError.self) {
      _ = try await repository.fetchDidDoc(for: did)
    }
    #expect(error?.status == .internalServerError)
  }

  @Test
  func fetchDidDoc_whenDidLogIsInvalid_throwsResolveError() async throws {
    let did = try Did(did: Did.Mock.identifier)
    let invalidDidLog = Data("[\"not-a-did-log\"]".utf8)

    NetworkContainer.shared.endpointClosure.register {
      .networkResponse(200, invalidDidLog)
    }

    await #expect(throws: DidResolveError.self) {
      _ = try await repository.fetchDidDoc(for: did)
    }
  }

  // MARK: Private

  private static let referenceDate = Date(timeIntervalSince1970: 1_000_000)
  private static let maxTimeToLive: TimeInterval = 20 * 60
  private static let didLogTimeToLive: TimeInterval = 60 * 60

  private var repository: DidResolverRepository {
    DidResolverRepository()
  }

  private func mockDidLogResponse(onFetch: Confirmation? = nil) {
    NetworkContainer.shared.endpointByTargetClosure.register {
      { _ in
        onFetch?()
        return .networkResponse(200, Data(Did.Mock.log.utf8))
      }
    }
  }

  private func advanceTime(by interval: TimeInterval) {
    Container.shared.currentDate.register { Self.referenceDate.addingTimeInterval(interval) }
  }

}
