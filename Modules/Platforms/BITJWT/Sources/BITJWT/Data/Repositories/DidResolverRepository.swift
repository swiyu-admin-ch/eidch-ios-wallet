import BITCore
import BITNetworking
import DidResolver
import FactoryKit
import Foundation
import Spyable

// MARK: - DidResolverRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol DidResolverRepositoryProtocol: Sendable {
  func fetchDidDoc(for did: Did) async throws -> DidDoc
}

// MARK: - DidResolverRepository

struct DidResolverRepository: DidResolverRepositoryProtocol {

  // MARK: Internal

  func fetchDidDoc(for did: Did) async throws -> DidDoc {
    guard let url = URL(string: did.getHttpsUrl()) else {
      throw DidResolverRepositoryError.invalidDidUrl
    }

    let didDocExtended = try await didDocCache.get(
      for: url,
      timeToLive: { timeToLive(for: $0) },
      fetch: {
        let log = try await networkService.request(DidResolverEndpoint.didLog(url: url)).mapString()
        return try did.resolveAll(didLog: log)
      })

    return didDocExtended.getDidDoc()
  }

  // MARK: Private

  @Injected(\.didDocCache) private var didDocCache
  @Injected(\.maxDidDocTimeToLive) private var maxTimeToLive
  @Injected(\NetworkContainer.service) private var networkService

  private func timeToLive(for didDoc: DidDocExtended) -> TimeInterval? {
    guard let ttl = didDoc.getDidMethodParameters()["ttl"]?.getI64Value(), ttl > 0 else {
      return nil
    }

    return min(TimeInterval(ttl), maxTimeToLive)
  }

}

// MARK: - DidResolverRepositoryError

enum DidResolverRepositoryError: String, Sendable, AppError, Equatable {
  case invalidDidUrl = "DI300"

  var failureReason: String? {
    switch self {
    case .invalidDidUrl: "DID resolves to an invalid URL"
    }
  }
}
