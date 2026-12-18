import BITCore
import BITCrypto
import BITEntities
import FactoryKit
import Foundation
import RealmSwift

// MARK: - MediaEntity

extension MediaEntity {

  // MARK: Lifecycle

  public convenience init(data: Data, type: MediaType, mimeType: String?) {
    self.init()
    contentHash = SHA256Hasher().hash(data).hexString
    self.type = type
    self.mimeType = mimeType
    self.data = data
    createdAt = Container.shared.currentDate()
  }

  // MARK: Public

  public static func validated(data: Data, type: MediaType, mimeType: String?) throws(MediaEntityError) -> MediaEntity {
    guard data.count <= RealmLimits.maximumBinarySize else {
      throw .dataTooLarge(byteCount: data.count)
    }

    return MediaEntity(data: data, type: type, mimeType: mimeType)
  }
}

// MARK: - MediaEntityError

public enum MediaEntityError: Error, Equatable {
  case dataTooLarge(byteCount: Int)
}
