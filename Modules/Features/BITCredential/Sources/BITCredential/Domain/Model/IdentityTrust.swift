import Foundation

// MARK: - IdentityTrust

public enum IdentityTrust: Equatable, Hashable, Sendable {
  case trusted
  case untrusted
  case unknown
  case trustedCheckApp
}
