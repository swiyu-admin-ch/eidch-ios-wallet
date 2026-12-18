import BITCore
import BITEntities
import FactoryKit
import Foundation

extension BatchEntity {

  public var displayItem: BatchItemEntity? {
    CredentialRules.selectedItem(in: self)
  }

  public func status(
    of statusListState: BatchItemEntity.StatusListState,
    at date: Date,
    dateBuffer: TimeInterval = Container.shared.dateBuffer())
    -> CredentialStatus
  {
    CredentialRules.status(
      of: statusListState,
      in: self,
      businessExpiresAt: CredentialRules.businessExpiresAt(of: self),
      at: date,
      dateBuffer: dateBuffer)
  }
}
