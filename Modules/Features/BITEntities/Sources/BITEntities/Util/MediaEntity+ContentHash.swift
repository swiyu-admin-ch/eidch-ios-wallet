import BITCore
import BITCrypto
import FactoryKit
import Foundation

extension MediaEntity {

  public convenience init(data: Data, type: MediaType, mimeType: String?) {
    self.init()
    contentHash = SHA256Hasher().hash(data).hexString
    self.type = type
    self.mimeType = mimeType
    self.data = data
    createdAt = Container.shared.currentDate()
  }
}
