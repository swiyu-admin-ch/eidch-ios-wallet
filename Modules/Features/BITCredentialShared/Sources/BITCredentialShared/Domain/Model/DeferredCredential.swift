import BITAnyCredentialFormat
import BITCore
import BITEntities
import BITOpenID
import FactoryKit
import Foundation

// MARK: - DeferredCredential

public struct DeferredCredential: Codable, CredentialProtocol, @unchecked Sendable {

  // MARK: Lifecycle

  public init(
    id: UUID = UUID(),
    transactionId: String,
    createdAt: Date = Container.shared.currentDate(),
    progressionState: ProgressionState = .inProgress,
    format: CredentialFormat,
    issuerUrl: URL,
    selectedConfigurationId: String? = nil,
    issuerDisplays: [CredentialIssuerDisplay] = [],
    displays: [CredentialDisplay] = [],
    pollingInterval: Int = Self.defaultPollingInterval,
    keyBindings: [KeyBinding] = [],
    polledAt: Date? = nil,
    authentication: CredentialAuthentication,
    issuerDid: String? = nil,
    media: [CredentialMedia] = [])
  {
    self.id = id
    self.transactionId = transactionId
    self.createdAt = createdAt
    self.progressionState = progressionState
    self.pollingInterval = pollingInterval
    self.polledAt = polledAt
    self.format = format
    self.issuerUrl = issuerUrl
    self.issuerDisplays = issuerDisplays
    self.displays = displays
    self.keyBindings = keyBindings
    self.selectedConfigurationId = selectedConfigurationId
    self.authentication = authentication
    self.issuerDid = issuerDid
    self.media = media
  }

  public init(_ entity: CredentialEntity) throws {
    guard
      entity.isDeferred,
      let batch = entity.pendingBatch,
      let transactionId = batch.transactionId,
      let issuerUrl = URL(string: entity.issuerUrl)
    else {
      throw DeferredCredentialError.invalidEntity
    }

    self.init(
      id: entity.id,
      transactionId: transactionId,
      createdAt: entity.createdAt,
      progressionState: CredentialRules.deferredProgressionState(of: batch),
      format: CredentialFormat(rawValue: batch.format.rawValue) ?? .vcSdJwt,
      issuerUrl: issuerUrl,
      selectedConfigurationId: entity.selectedConfigurationId,
      pollingInterval: batch.deferredPollingInterval ?? Self.defaultPollingInterval,
      keyBindings: batch.items.compactMap { $0.keyBinding.map(KeyBinding.init) },
      polledAt: entity.lastCredentialRequestAttemptAt,
      authentication: CredentialAuthentication(entity.authentication),
      issuerDid: entity.issuerDid,
      media: batch.media.compactMap(CredentialMedia.init))
  }

  // MARK: Public

  public enum ProgressionState: String, Codable, Sendable {
    case inProgress
    case invalid
    case issuanceFailed
    case walletError
  }

  public static let defaultPollingInterval = 5

  public let format: CredentialFormat
  public let issuerUrl: URL
  public let selectedConfigurationId: String?
  public let createdAt: Date
  public var issuerDisplays: [CredentialIssuerDisplay]
  public var displays: [CredentialDisplay]

  public var pollingInterval: Int
  public var polledAt: Date?

  public let transactionId: String
  public let authentication: CredentialAuthentication
  public var issuerDid: String?
  public var media = [CredentialMedia]()

  public var keyBindings: [KeyBinding]
  public var progressionState: ProgressionState

  public var id: UUID

  // MARK: Private

  private enum CodingKeys: String, CodingKey {
    case format
    case issuerUrl
    case selectedConfigurationId
    case createdAt
    case issuerDisplays
    case displays
    case pollingInterval
    case polledAt
    case transactionId
    case authentication
    case issuerDid
    case keyBindings
    case progressionState
    case id
  }
}

// MARK: Equatable

extension DeferredCredential: Equatable {
  public static func == (lhs: DeferredCredential, rhs: DeferredCredential) -> Bool {
    lhs.format == rhs.format &&
      lhs.issuerUrl == rhs.issuerUrl &&
      lhs.createdAt == rhs.createdAt &&
      lhs.issuerDisplays.allSatisfy(rhs.issuerDisplays.contains) && rhs.issuerDisplays.allSatisfy(lhs.issuerDisplays.contains) &&
      lhs.displays.allSatisfy(rhs.displays.contains) && rhs.displays.allSatisfy(lhs.displays.contains) &&
      lhs.progressionState == rhs.progressionState &&
      lhs.pollingInterval == rhs.pollingInterval &&
      lhs.polledAt == rhs.polledAt &&
      lhs.authentication == rhs.authentication &&
      lhs.issuerDid == rhs.issuerDid &&
      lhs.transactionId == rhs.transactionId &&
      lhs.selectedConfigurationId == rhs.selectedConfigurationId &&
      lhs.media == rhs.media
  }
}

// MARK: Hashable

extension DeferredCredential: Hashable {
  public func hash(into hasher: inout Hasher) {
    hasher.combine(id)
    hasher.combine(format)
    hasher.combine(createdAt)
    hasher.combine(progressionState)
    hasher.combine(pollingInterval)
    hasher.combine(polledAt)
    hasher.combine(authentication)
    hasher.combine(transactionId)
    hasher.combine(selectedConfigurationId)
    hasher.combine(issuerDid)
  }
}

// MARK: - DeferredCredentialError

enum DeferredCredentialError: String, AppError {
  case invalidEntity = "DC000"

  var failureReason: String? {
    switch self {
    case .invalidEntity: "Saved deferred credential entity is missing some information"
    }
  }
}
