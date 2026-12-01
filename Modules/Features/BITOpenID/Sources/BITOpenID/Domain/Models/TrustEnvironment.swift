import FactoryKit

public enum TrustEnvironment: String, Equatable, Codable, Sendable {
  case swiyu
  case external

  public init(did: String) {
    if did.firstMatch(of: Container.shared.trustEnvironmentDidRegex()) != nil {
      self = .swiyu
    } else {
      self = .external
    }
  }
}
