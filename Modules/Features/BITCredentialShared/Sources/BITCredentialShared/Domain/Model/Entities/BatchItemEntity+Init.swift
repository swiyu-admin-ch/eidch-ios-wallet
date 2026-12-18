import BITEntities
import Foundation

extension BatchItemEntity {

  public convenience init(_ bundleItem: BundleItem, keyBinding: KeyBindingEntity?, createdAt: Date) {
    self.init()
    id = bundleItem.id
    payload = bundleItem.payload
    self.keyBinding = keyBinding
    statusListState = CredentialRules.statusListState(for: bundleItem.status) ?? .unknown
    presentationCount = bundleItem.presented ? 1 : 0
    self.createdAt = createdAt
  }

  public convenience init(pendingFor keyBinding: KeyBindingEntity?, createdAt: Date) {
    self.init()
    id = UUID()
    self.keyBinding = keyBinding
    self.createdAt = createdAt
  }
}
