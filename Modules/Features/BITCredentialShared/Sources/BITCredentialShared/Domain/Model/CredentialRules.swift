import BITAnyCredentialFormat
import BITCore
import BITEntities
import BITSdJWT
import FactoryKit
import Foundation

// MARK: - CredentialRules

public enum CredentialRules {

  // MARK: Public

  public static func statusListState(for status: CredentialStatus) -> BatchItemEntity.StatusListState? {
    switch status {
    case .valid: .valid
    case .suspended: .suspended
    case .revoked: .revoked
    case .businessExpired,
         .expired,
         .notYetValid,
         .unknown,
         .unsupported: nil
    }
  }

  public static func batchState(for state: DeferredCredential.ProgressionState) -> BatchEntity.State {
    switch state {
    case .issuanceFailed: .issuanceFailed
    case .walletError: .walletError
    case .inProgress,
         .invalid: .notYetAccepted
    }
  }

  public static func displayBatch(
    of batches: [BatchEntity],
    at now: Date = Container.shared.currentDate(),
    dateBuffer: TimeInterval = Container.shared.dateBuffer())
    -> BatchEntity?
  {
    presentableBatch(of: batches, at: now, dateBuffer: dateBuffer) ?? latest(of: batches.filter(isIssued))
  }

  // MARK: Internal

  enum Kind: Equatable {
    case verifiable
    case deferred
  }

  static func kind(of batches: [BatchEntity]) -> Kind? {
    if batches.contains(where: isIssued) {
      return .verifiable
    }
    if batches.contains(where: isPending) {
      return .deferred
    }
    return nil
  }

  static func isIssued(_ batch: BatchEntity) -> Bool {
    batch.transactionId == nil
  }

  static func isPending(_ batch: BatchEntity) -> Bool {
    batch.transactionId != nil
  }

  static func presentableBatch(of batches: [BatchEntity], at now: Date, dateBuffer: TimeInterval) -> BatchEntity? {
    let acceptedBatches = batches.filter { isIssued($0) && $0.state == .accepted }
    guard let newestAccepted = latest(of: acceptedBatches), !hasEnded(newestAccepted, at: now) else { return nil }
    guard
      let newestStarted = latest(of: acceptedBatches.filter { hasStarted($0, at: now, dateBuffer: dateBuffer) }),
      !hasEnded(newestStarted, at: now)
    else { return nil }
    return newestStarted
  }

  static func presentableItem(of batches: [BatchEntity], at now: Date, dateBuffer: TimeInterval) -> BatchItemEntity? {
    presentableBatch(of: batches, at: now, dateBuffer: dateBuffer).flatMap(selectedItem(in:))
  }

  static func selectedItem(in batch: BatchEntity) -> BatchItemEntity? {
    batch.items
      .filter { $0.payload != nil }
      .min { ($0.statusListState.selectionRank, $0.presentationCount) < ($1.statusListState.selectionRank, $1.presentationCount) }
  }

  static func olderBatches(of batches: [BatchEntity], at now: Date, dateBuffer: TimeInterval) -> [BatchEntity] {
    guard
      let displayBatch = displayBatch(of: batches, at: now, dateBuffer: dateBuffer),
      hasStarted(displayBatch, at: now, dateBuffer: dateBuffer)
    else { return [] }
    return batches.filter { isIssued($0) && $0.createdAt < displayBatch.createdAt }
  }

  static func firstAcceptedBatch(of batches: [BatchEntity]) -> BatchEntity? {
    batches
      .filter { isIssued($0) && $0.state == .accepted }
      .min { $0.createdAt < $1.createdAt }
  }

  static func notYetValidBatches(
    of batches: [BatchEntity],
    replacedBy batch: BatchEntity,
    at now: Date,
    dateBuffer: TimeInterval)
    -> [BatchEntity]
  {
    guard isNotYetValid(batch, at: now, dateBuffer: dateBuffer) else { return [] }
    let firstAcceptedBatchId = firstAcceptedBatch(of: batches)?.id
    return batches.filter { $0.id != firstAcceptedBatchId && isNotYetValid($0, at: now, dateBuffer: dateBuffer) }
  }

  static func isNotYetValid(_ batch: BatchEntity, at now: Date, dateBuffer: TimeInterval) -> Bool {
    isIssued(batch) && batch.state == .accepted && !hasStarted(batch, at: now, dateBuffer: dateBuffer)
  }

  static func hasStarted(_ batch: BatchEntity, at now: Date, dateBuffer: TimeInterval) -> Bool {
    batch.validFrom.map { $0 <= now.addingTimeInterval(dateBuffer) } ?? true
  }

  static func hasEnded(_ batch: BatchEntity, at now: Date) -> Bool {
    batch.validUntil.map { $0 < now } ?? false
  }

  static func pendingBatch(of batches: [BatchEntity]) -> BatchEntity? {
    batches.filter(isPending).max { $0.createdAt < $1.createdAt }
  }

  static func businessExpiresAt(of batch: BatchEntity) -> Date? {
    guard let payload = selectedItem(in: batch)?.payload else { return nil }
    return (try? Container.shared.vcSdJwsDecoder().decode(VcSdJwt.self, from: payload))?.businessExpiryDate
  }

  static func status(
    of item: BatchItemEntity,
    in batch: BatchEntity,
    businessExpiresAt: Date?,
    at now: Date,
    dateBuffer: TimeInterval)
    -> CredentialStatus
  {
    status(of: item.statusListState, in: batch, businessExpiresAt: businessExpiresAt, at: now, dateBuffer: dateBuffer)
  }

  static func status(
    of statusListState: BatchItemEntity.StatusListState,
    in batch: BatchEntity,
    businessExpiresAt: Date?,
    at now: Date,
    dateBuffer: TimeInterval)
    -> CredentialStatus
  {
    if let validUntil = batch.validUntil, validUntil < now {
      return .expired
    }

    if statusListState == .revoked {
      return .revoked
    }

    if let businessExpiresAt, businessExpiresAt < now {
      return .businessExpired
    }

    if let validFrom = batch.validFrom, validFrom > now.addingTimeInterval(dateBuffer) {
      return .notYetValid
    }

    return switch statusListState {
    case .valid: .valid
    case .suspended: .suspended
    case .revoked: .revoked
    case .unknown: .unknown
    }
  }

  static func progressionState(of batch: BatchEntity) -> VerifiableCredential.ProgressState {
    batch.state == .accepted ? .accepted : .unaccepted
  }

  static func deferredProgressionState(of batch: BatchEntity) -> DeferredCredential.ProgressionState {
    switch batch.state {
    case .issuanceFailed: .issuanceFailed
    case .walletError: .walletError
    case .accepted,
         .notYetAccepted: batch.deferredPollingInterval == nil ? .invalid : .inProgress
    }
  }

  static func batchData(of batch: BatchEntity) -> BatchData? {
    batch.items.count > 1 ? BatchData(batchSize: batch.items.count) : nil
  }

  // MARK: Private

  private static func latest(of batches: [BatchEntity]) -> BatchEntity? {
    batches.max { $0.createdAt < $1.createdAt }
  }
}

extension CredentialEntity {

  // MARK: Public

  public var isVerifiable: Bool {
    CredentialRules.kind(of: Array(batches)) == .verifiable
  }

  public var isDeferred: Bool {
    CredentialRules.kind(of: Array(batches)) == .deferred
  }

  public var issuedBatches: [BatchEntity] {
    batches.filter(CredentialRules.isIssued)
  }

  public var unacceptedBatches: [BatchEntity] {
    issuedBatches.filter { $0.state == .notYetAccepted }
  }

  public var pendingBatch: BatchEntity? {
    CredentialRules.pendingBatch(of: Array(batches))
  }

  public func displayBatch(
    at now: Date = Container.shared.currentDate(),
    dateBuffer: TimeInterval = Container.shared.dateBuffer())
    -> BatchEntity?
  {
    CredentialRules.displayBatch(of: Array(batches), at: now, dateBuffer: dateBuffer)
  }

  public func presentableItem(
    at now: Date = Container.shared.currentDate(),
    dateBuffer: TimeInterval = Container.shared.dateBuffer())
    -> BatchItemEntity?
  {
    CredentialRules.presentableItem(of: Array(batches), at: now, dateBuffer: dateBuffer)
  }

  public func olderBatches(
    at now: Date = Container.shared.currentDate(),
    dateBuffer: TimeInterval = Container.shared.dateBuffer())
    -> [BatchEntity]
  {
    CredentialRules.olderBatches(of: Array(batches), at: now, dateBuffer: dateBuffer)
  }

  public func notYetValidBatches(
    replacedBy batch: BatchEntity,
    at now: Date = Container.shared.currentDate(),
    dateBuffer: TimeInterval = Container.shared.dateBuffer())
    -> [BatchEntity]
  {
    CredentialRules.notYetValidBatches(of: Array(batches), replacedBy: batch, at: now, dateBuffer: dateBuffer)
  }

  public func batchItem(withId id: UUID) -> BatchItemEntity? {
    batches.flatMap(\.items).first { $0.id == id }
  }

  // MARK: Internal

  func notYetValidBatches(at now: Date, dateBuffer: TimeInterval) -> [BatchEntity] {
    batches.filter { CredentialRules.isNotYetValid($0, at: now, dateBuffer: dateBuffer) }
  }

}

extension BatchItemEntity.StatusListState {

  fileprivate var selectionRank: Int {
    switch self {
    case .valid: 0
    case .unknown: 1
    case .suspended: 2
    case .revoked: 3
    }
  }
}
