import BITCredentialShared
import BITEntities
import Foundation

extension MediaEntity {

  static func entities(from media: [CredentialMedia]) throws(MediaEntityError) -> [MediaEntity] {
    var seenHashes = Set<String>()
    var entities = [MediaEntity]()
    for item in media where !item.data.isEmpty {
      let entity = try validated(data: item.data, type: MediaType(item.kind), mimeType: item.mimeType)
      if seenHashes.insert(entity.contentHash).inserted {
        entities.append(entity)
      }
    }
    return entities
  }
}
