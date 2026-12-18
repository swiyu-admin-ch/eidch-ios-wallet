import BITCredentialShared
import BITEntities
import Foundation

extension BatchEntity {

  convenience init(_ credential: VerifiableCredential, createdAt: Date) throws {
    self.init()
    id = UUID()
    format = Format(credential.format)
    validFrom = credential.validFrom
    validUntil = credential.validUntil
    state = credential.progressionState == .accepted ? .accepted : .notYetAccepted
    self.createdAt = createdAt
    try items.append(objectsIn: credential.bundleItems.map { bundleItem in
      try BatchItemEntity(bundleItem, keyBinding: bundleItem.keyBinding.map { try KeyBindingEntity($0) }, createdAt: createdAt)
    })
    try media.append(objectsIn: MediaEntity.entities(from: credential.media))
  }

  convenience init(_ credential: DeferredCredential) throws {
    self.init()
    id = UUID()
    format = Format(credential.format)
    state = CredentialRules.batchState(for: credential.progressionState)
    transactionId = credential.transactionId
    deferredPollingInterval = credential.progressionState == .invalid ? nil : credential.pollingInterval
    createdAt = credential.createdAt
    try items.append(objectsIn: credential.keyBindings.map { keyBinding in
      try BatchItemEntity(pendingFor: KeyBindingEntity(keyBinding), createdAt: credential.createdAt)
    })
    try media.append(objectsIn: MediaEntity.entities(from: credential.media))
  }
}
