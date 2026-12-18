import Foundation
@testable import BITCredentialShared

// MARK: - Schema36ExpectedContents

struct Schema36ExpectedContents: Decodable {
  let verifiableCredentials: [ExpectedVerifiableCredential]
  let deferredCredentials: [ExpectedDeferredCredential]
}

// MARK: - ExpectedVerifiableCredential

struct ExpectedVerifiableCredential: Decodable {
  let id: UUID
  let createdAt: Date
  let refreshedAt: Date?
  let lastRefreshAttemptAt: Date?
  let progressionState: VerifiableCredential.ProgressState
  let bundleItems: [ExpectedBundleItem]
  let nextPresentableBundleItemId: UUID
  let format: String
  let issuerUrl: URL
  let selectedConfigurationId: String?
  let issuer: String
  let validFrom: Date?
  let validUntil: Date?
  let rawCredentialData: ExpectedRawCredentialData?
  let authentication: CredentialAuthentication
  let clusters: [CredentialClaimCluster]
  let issuerDisplays: [CredentialIssuerDisplay]
  let displays: [CredentialDisplay]
}

// MARK: - ExpectedRawCredentialData

struct ExpectedRawCredentialData: Decodable {
  let rawOIDMetadata: Data?
  let rawOcaBundle: Data?
  let rawVcSchema: Data?
}

// MARK: - ExpectedBundleItem

struct ExpectedBundleItem: Decodable {
  let id: UUID
  let payload: Data
  let status: String
  let presented: Bool
  let keyBinding: ExpectedKeyBinding?
}

// MARK: - ExpectedKeyBinding

struct ExpectedKeyBinding: Decodable {
  let id: UUID
}

// MARK: - ExpectedDeferredCredential

struct ExpectedDeferredCredential: Decodable {
  let id: UUID
  let transactionId: String
  let createdAt: Date
  let progressionState: String
  let format: String
  let issuerUrl: URL
  let selectedConfigurationId: String?
  let pollingInterval: Int
  let polledAt: Date?
  let keyBindings: [ExpectedKeyBinding]
  let rawCredentialData: ExpectedRawCredentialData?
  let authentication: CredentialAuthentication
  let issuerDisplays: [CredentialIssuerDisplay]
  let displays: [CredentialDisplay]
}
