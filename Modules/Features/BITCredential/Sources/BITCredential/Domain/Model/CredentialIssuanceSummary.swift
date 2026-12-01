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
    guard let verifiableCredential = entity.verifiableCredential else { return nil }

    issuedAt = entity.createdAt
    refreshedAt = verifiableCredential.refreshedAt
    available = verifiableCredential.bundleItems.count(where: { !$0.presented })
    total = verifiableCredential.bundleItems.count
  }

  // MARK: Public

  public let issuedAt: Date
  public let refreshedAt: Date?
  public let available: Int
  public let total: Int
}
