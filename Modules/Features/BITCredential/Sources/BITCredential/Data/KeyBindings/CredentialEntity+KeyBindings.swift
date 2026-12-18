import BITCore
import BITCredentialShared
import BITEntities
import FactoryKit
import Foundation

extension CredentialEntity {

  var ownedKeyBindings: [KeyBindingEntity] {
    let itemKeyBindings: [KeyBindingEntity] = batches.flatMap(\.items).compactMap(\.keyBinding)
    return (itemKeyBindings + [authentication?.dpopKeyBinding].compactMap { $0 }).withoutDuplicates
  }

  func olderBatchKeyBindings(at now: Date = Container.shared.currentDate()) -> [KeyBindingEntity] {
    keyBindings(onlyUsedBy: olderBatches(at: now))
  }

  func keyBindings(onlyUsedBy releasedBatches: [BatchEntity]) -> [KeyBindingEntity] {
    guard !releasedBatches.isEmpty else { return [] }

    let releasedBatchIds = Set(releasedBatches.map(\.id))
    let keptItemKeyBindingIds = batches
      .filter { !releasedBatchIds.contains($0.id) }
      .flatMap(\.items)
      .compactMap(\.keyBinding?.id)
    let keptIds = Set(keptItemKeyBindingIds + [authentication?.dpopKeyBinding?.id].compactMap { $0 })
    return releasedBatches.flatMap(\.items).compactMap(\.keyBinding).filter { !keptIds.contains($0.id) }.withoutDuplicates
  }

  func dpopKeyBindings(replacedBy authentication: CredentialAuthentication) -> [KeyBindingEntity] {
    guard let current = self.authentication?.dpopKeyBinding, current.id != authentication.dpopBinding?.id else { return [] }
    return [current]
  }
}
