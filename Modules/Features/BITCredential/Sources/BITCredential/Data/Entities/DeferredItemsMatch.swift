import BITCredentialShared
import BITEntities
import Foundation

struct DeferredItemsMatch {

  // MARK: Lifecycle

  init(pendingItems: [BatchItemEntity], issuedItems: [BundleItem]) {
    var queuedIndicesByKeyBindingId = [UUID: ArraySlice<Int>]()
    for (index, issuedItem) in issuedItems.enumerated() {
      if let keyBindingId = issuedItem.keyBinding?.id {
        queuedIndicesByKeyBindingId[keyBindingId, default: []].append(index)
      }
    }
    var matchedIndices = Set<Int>()
    var matched = [(pending: BatchItemEntity, issued: BundleItem)]()
    var unmatchedPending = [BatchItemEntity]()
    for pendingItem in pendingItems {
      guard
        let keyBindingId = pendingItem.keyBinding?.id,
        let index = queuedIndicesByKeyBindingId[keyBindingId]?.popFirst()
      else {
        unmatchedPending.append(pendingItem)
        continue
      }
      matchedIndices.insert(index)
      matched.append((pendingItem, issuedItems[index]))
    }
    self.matched = matched
    self.unmatchedPending = unmatchedPending
    unmatchedIssued = issuedItems.indices.filter { !matchedIndices.contains($0) }.map { issuedItems[$0] }
  }

  // MARK: Internal

  let matched: [(pending: BatchItemEntity, issued: BundleItem)]
  let unmatchedPending: [BatchItemEntity]
  let unmatchedIssued: [BundleItem]

  var releasedKeyBindings: [KeyBindingEntity] {
    let matchedKeyBindingIds = Set(matched.compactMap(\.pending.keyBinding?.id))
    return unmatchedPending.compactMap(\.keyBinding).filter { !matchedKeyBindingIds.contains($0.id) }.withoutDuplicates
  }
}
