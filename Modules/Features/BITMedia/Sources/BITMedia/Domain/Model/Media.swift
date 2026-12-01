import BITCore
import BITEntities
import Foundation

// MARK: - Media

public struct Media: Equatable, Sendable {
  public let hash: String
  public let type: MediaType
  public let mimeType: MimeType?
  public let data: Data
  public let createdAt: Date
}

extension Media {
  init(_ entity: MediaEntity) {
    self.init(
      hash: entity.contentHash,
      type: MediaType(entity.type),
      mimeType: entity.mimeType.flatMap { MimeType(rawValue: $0) },
      data: entity.data,
      createdAt: entity.createdAt)
  }
}
