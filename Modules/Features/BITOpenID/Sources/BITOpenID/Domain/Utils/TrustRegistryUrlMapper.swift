import BITCore
import BITJWT
import FactoryKit
import Foundation
import RegexBuilder
import Spyable

// MARK: - TrustRegistryUrlMapperProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol TrustRegistryUrlMapperProtocol: Sendable {
  func map(did: String) throws -> URL
}

// MARK: - TrustRegistryUrlMapperError

public enum TrustRegistryUrlMapperError: String, AppError {
  case cannotParseTrustRegistryDomain = "TR300"

  public var failureReason: String? {
    switch self {
    case .cannotParseTrustRegistryDomain: "Actor DID does not map to a trust registry"
    }
  }
}

// MARK: - TrustRegistryUrlMapper

struct TrustRegistryUrlMapper: TrustRegistryUrlMapperProtocol {

  // MARK: Internal

  func map(did: String) throws -> URL {
    guard
      let baseRegistryDomain = try getBaseRegistryDomain(from: did),
      let trustRegistryDomain = trustRegistryMapping[baseRegistryDomain],
      let trustRegistryURL = URL(string: "https://\(trustRegistryDomain)")
    else {
      throw TrustRegistryUrlMapperError.cannotParseTrustRegistryDomain
    }
    return trustRegistryURL
  }

  // MARK: Private

  @Injected(\.trustRegistryMapping) private var trustRegistryMapping: [String: String]
  @Injected(\.didResolverHelper) private var didResolverHelper: DidResolverHelperProtocol

  private func getBaseRegistryDomain(from did: String) throws -> String? {
    let url = try didResolverHelper.getURL(from: did)
    return url.host()
  }
}
