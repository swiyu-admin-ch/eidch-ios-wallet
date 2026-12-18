import BITAnyCredentialFormat
import BITEntities
import Foundation

public struct BundleItem: Codable, Equatable, Hashable, Identifiable, Sendable {

  // MARK: Lifecycle

  public init(
    id: UUID = UUID(),
    payload: CredentialPayload,
    status: CredentialStatus = .unknown,
    presented: Bool = false,
    keyBinding: KeyBinding? = nil)
  {
    self.id = id
    self.payload = payload
    self.status = status
    self.presented = presented
    self.keyBinding = keyBinding
  }

  init(_ entity: BatchItemEntity, status: CredentialStatus) {
    self.init(
      id: entity.id,
      payload: entity.payload ?? Data(),
      status: status,
      presented: entity.presentationCount > 0,
      keyBinding: entity.keyBinding.map(KeyBinding.init))
  }

  // MARK: Public

  public let id: UUID
  public var payload: CredentialPayload
  public var status: CredentialStatus
  public var presented: Bool
  public var keyBinding: KeyBinding?
}
