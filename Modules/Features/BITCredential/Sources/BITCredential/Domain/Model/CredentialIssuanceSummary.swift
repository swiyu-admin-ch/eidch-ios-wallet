import BITCredentialShared
import BITEntities
import Foundation

// MARK: - CredentialIssuanceSummary

public struct CredentialIssuanceSummary: Equatable {

  // MARK: Lifecycle

  public init(issuedAt: Date, refreshedAt: Date? = nil, available: Int, total: Int) {
    self.issuedAt = issuedAt
    self.refreshedAt = refreshedAt
    self.available = available
    self.total = total
  }

  public init?(_ entity: CredentialEntity) {
    guard let credential = try? VerifiableCredential(entity) else { return nil }

    self.init(credential)
  }

  public init(_ credential: VerifiableCredential) {
    let bundleItems = credential.bundleItems
    issuedAt = credential.createdAt
    refreshedAt = credential.refreshedAt
    available = bundleItems.count(where: { !$0.presented })
    total = bundleItems.count
    withExtendedLifetime(bundleItems) {} // retain the bundleItems in memory (https://livsycode.com/swift/exploring-withextendedlifetime-in-swift/)
  }

  // MARK: Public

  public let issuedAt: Date
  public let refreshedAt: Date?
  public let available: Int
  public let total: Int
}
