import BITAnyCredentialFormat
import BITCore
import BITEntities
import BITOpenID
import FactoryKit
import Foundation

// MARK: - VerifiableCredential

public struct VerifiableCredential: Codable, CredentialProtocol, Sendable {

  // MARK: Lifecycle

  public init(
    id: UUID = UUID(),
    createdAt: Date = Container.shared.currentDate(),
    refreshedAt: Date? = nil,
    lastRefreshAttemptAt: Date? = nil,
    progressionState: ProgressState = .unaccepted,
    bundleItems: [BundleItem] = [],
    nextPresentableBundleItemId: UUID? = nil,
    displayBundleItemId: UUID? = nil,
    clusters: [CredentialClaimCluster] = [],
    format: CredentialFormat,
    issuerUrl: URL,
    selectedConfigurationId: String? = nil,
    issuer: String,
    batchData: BatchData? = nil,
    authentication: CredentialAuthentication,
    issuerDisplays: [CredentialIssuerDisplay] = [],
    displays: [CredentialDisplay] = [],
    validFrom: Date? = nil,
    validUntil: Date? = nil,
    media: [CredentialMedia] = [])
  {
    self.id = id
    self.createdAt = createdAt
    self.refreshedAt = refreshedAt
    self.lastRefreshAttemptAt = lastRefreshAttemptAt
    self.progressionState = progressionState
    self.bundleItems = bundleItems
    self.nextPresentableBundleItemId = nextPresentableBundleItemId
    self.displayBundleItemId = displayBundleItemId
    self.issuer = issuer
    self.clusters = clusters
    self.validFrom = validFrom
    self.validUntil = validUntil
    self.format = format
    self.issuerUrl = issuerUrl
    self.selectedConfigurationId = selectedConfigurationId
    self.batchData = batchData
    self.authentication = authentication
    self.issuerDisplays = issuerDisplays
    self.displays = displays
    self.media = media
    environment = TrustEnvironment(did: issuer)
  }

  public init(_ entity: CredentialEntity) throws {
    let now = Container.shared.currentDate()
    let dateBuffer = Container.shared.dateBuffer()

    guard
      entity.isVerifiable,
      let batch = entity.displayBatch(at: now, dateBuffer: dateBuffer),
      let issuer = entity.issuerDid,
      let issuerUrl = entity.issuerUrlWithFallback
    else {
      throw VerifiableCredentialError.invalidEntity
    }

    let businessExpiresAt = CredentialRules.businessExpiresAt(of: batch)
    let bundleItems: [BundleItem] = batch.items.map { item in
      BundleItem(item, status: CredentialRules.status(of: item, in: batch, businessExpiresAt: businessExpiresAt, at: now, dateBuffer: dateBuffer))
    }

    self.init(
      id: entity.id,
      createdAt: entity.createdAt,
      refreshedAt: entity.refreshedAt,
      lastRefreshAttemptAt: entity.lastCredentialRequestAttemptAt,
      progressionState: CredentialRules.progressionState(of: batch),
      bundleItems: bundleItems,
      nextPresentableBundleItemId: entity.presentableItem(at: now, dateBuffer: dateBuffer)?.id,
      displayBundleItemId: CredentialRules.selectedItem(in: batch)?.id,
      format: CredentialFormat(rawValue: batch.format.rawValue) ?? .vcSdJwt,
      issuerUrl: issuerUrl,
      selectedConfigurationId: entity.selectedConfigurationId,
      issuer: issuer,
      batchData: CredentialRules.batchData(of: batch),
      authentication: CredentialAuthentication(entity.authentication),
      validFrom: batch.validFrom,
      validUntil: batch.validUntil,
      media: batch.media.compactMap(CredentialMedia.init))
    hasNotYetValidBatch = !entity.notYetValidBatches(at: now, dateBuffer: dateBuffer).isEmpty
  }

  // MARK: Public

  public var clusters: [CredentialClaimCluster]
  public var bundleItems: [BundleItem]
  public var nextPresentableBundleItemId: UUID?
  public var displayBundleItemId: UUID?

  public var validFrom: Date?
  public var validUntil: Date?

  public var format: CredentialFormat
  public var issuerUrl: URL
  public var selectedConfigurationId: String?
  public var batchData: BatchData?
  public var authentication: CredentialAuthentication

  public var issuerDisplays: [CredentialIssuerDisplay]
  public var displays: [CredentialDisplay]
  public var environment = TrustEnvironment.external

  public var id: UUID
  public let createdAt: Date
  public var refreshedAt: Date?
  public var lastRefreshAttemptAt: Date?

  public var progressionState: ProgressState
  public var hasNotYetValidBatch = false

  public let issuer: String
  public var media = [CredentialMedia]()

  public var keyBindings: [KeyBinding] {
    bundleItems.compactMap(\.keyBinding)
  }

  public var presentableBundleItem: BundleItem? {
    nextPresentableBundleItemId.flatMap { id in bundleItems.first { $0.id == id } }
  }

  public var displayBundleItem: BundleItem? {
    presentableBundleItem ?? displayBundleItemId.flatMap { id in bundleItems.first { $0.id == id } }
  }

  public var status: CredentialStatus {
    displayBundleItem?.status ?? .unknown
  }

  public var isRevoked: Bool {
    status == .revoked
  }

  public var resolvedClusters: [CredentialClaimCluster] {
    clusters.map { cluster in
      cluster.resolvePathTemplates(using: clusters)
    }
  }

  // MARK: Private

  private enum CodingKeys: String, CodingKey {
    case id
    case createdAt
    case refreshedAt
    case lastRefreshAttemptAt
    case progressionState
    case bundleItems
    case nextPresentableBundleItemId
    case displayBundleItemId
    case issuer
    case clusters
    case validFrom
    case validUntil
    case format
    case issuerUrl
    case selectedConfigurationId
    case batchData
    case authentication
    case issuerDisplays
    case displays
  }

}

// MARK: Equatable

extension VerifiableCredential: Equatable {

  public static func == (lhs: VerifiableCredential, rhs: VerifiableCredential) -> Bool {
    lhs.id == rhs.id &&
      lhs.createdAt == rhs.createdAt &&
      lhs.refreshedAt == rhs.refreshedAt &&
      lhs.lastRefreshAttemptAt == rhs.lastRefreshAttemptAt &&
      lhs.progressionState == rhs.progressionState &&
      lhs.hasNotYetValidBatch == rhs.hasNotYetValidBatch &&
      lhs.bundleItems == rhs.bundleItems &&
      lhs.nextPresentableBundleItemId == rhs.nextPresentableBundleItemId &&
      lhs.displayBundleItemId == rhs.displayBundleItemId &&
      lhs.issuer == rhs.issuer &&
      lhs.validFrom == rhs.validFrom &&
      lhs.validUntil == rhs.validUntil &&
      lhs.batchData == rhs.batchData &&
      lhs.authentication == rhs.authentication &&
      lhs.format == rhs.format &&
      lhs.issuerUrl == rhs.issuerUrl &&
      lhs.selectedConfigurationId == rhs.selectedConfigurationId &&
      lhs.media == rhs.media &&
      lhs.clusters.allSatisfy(rhs.clusters.contains) && rhs.clusters.allSatisfy(lhs.clusters.contains) &&
      lhs.issuerDisplays.allSatisfy(rhs.issuerDisplays.contains) && rhs.issuerDisplays.allSatisfy(lhs.issuerDisplays.contains) &&
      lhs.displays.allSatisfy(rhs.displays.contains) && rhs.displays.allSatisfy(lhs.displays.contains)
  }
}

// MARK: VerifiableCredential.ProgressState

extension VerifiableCredential {

  public enum ProgressState: String, Codable, CaseIterable, Sendable {
    case accepted
    case unaccepted
  }
}

// MARK: Hashable

extension VerifiableCredential: Hashable {

  public func hash(into hasher: inout Hasher) {
    hasher.combine(id)
    hasher.combine(createdAt)
    hasher.combine(refreshedAt)
    hasher.combine(lastRefreshAttemptAt)
    hasher.combine(bundleItems)
    hasher.combine(nextPresentableBundleItemId)
    hasher.combine(displayBundleItemId)
    hasher.combine(issuer)
    hasher.combine(validFrom)
    hasher.combine(validUntil)
    hasher.combine(batchData)
    hasher.combine(authentication)
  }
}

extension CredentialClaimCluster {

  fileprivate func resolvePathTemplates(using clusters: [CredentialClaimCluster]) -> Self {
    var copy = self
    copy.childClusters = childClusters.map { $0.resolvePathTemplates(using: clusters) }
    copy.displays = displays.map { $0.resolvePathTemplates(using: clusters, indices: path.allIndices) }
    return copy
  }
}

extension ClusterDisplay {

  fileprivate func resolvePathTemplates(using clusters: [CredentialClaimCluster], indices: [Int]) -> Self {
    var copy = self
    copy.name = name.resolvePathTemplates(using: clusters, indices: indices)
    return copy
  }
}

// MARK: - VerifiableCredentialError

enum VerifiableCredentialError: String, AppError {
  case invalidEntity = "VC000"

  var failureReason: String? {
    switch self {
    case .invalidEntity: "Saved verifiable credential entity is missing some information"
    }
  }
}
