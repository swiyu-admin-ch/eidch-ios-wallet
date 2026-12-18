import BITEntities
import Foundation
import Testing
@testable import BITCredentialShared

private func date(_ seconds: TimeInterval) -> Date {
  Date(timeIntervalSince1970: seconds)
}

private func makeBatch(
  state: BatchEntity.State = .accepted,
  validFrom: Date? = nil,
  validUntil: Date? = nil,
  transactionId: String? = nil,
  deferredPollingInterval: Int? = nil,
  createdAt: Date = Date(timeIntervalSince1970: 0),
  items: [BatchItemEntity] = [BatchItemEntity.Mock.create(payload: Data())])
  -> BatchEntity
{
  BatchEntity.Mock.create(
    validFrom: validFrom,
    validUntil: validUntil,
    state: state,
    transactionId: transactionId,
    deferredPollingInterval: deferredPollingInterval,
    createdAt: createdAt,
    items: items)
}

// MARK: - CredentialRulesTests

@Suite
struct CredentialRulesTests {

  // MARK: Internal

  @Test
  func kind_issuedBatch_isVerifiable() {
    #expect(CredentialRules.kind(of: [makeBatch(transactionId: "pending"), makeBatch()]) == .verifiable)
  }

  @Test
  func kind_onlyPendingBatches_isDeferred() {
    #expect(CredentialRules.kind(of: [makeBatch(transactionId: "pending")]) == .deferred)
  }

  @Test
  func kind_noBatch_isNothing() {
    #expect(CredentialRules.kind(of: [BatchEntity]()) == nil)
  }

  @Test
  func firstAcceptedBatch_isTheOldestIssuedAcceptedBatch() {
    let unaccepted = makeBatch(state: .notYetAccepted, createdAt: date(1))
    let pending = makeBatch(transactionId: "pending", createdAt: date(2))
    let first = makeBatch(createdAt: date(3))
    let later = makeBatch(createdAt: date(4))

    #expect(CredentialRules.firstAcceptedBatch(of: [later, pending, first, unaccepted])?.id == first.id)
  }

  @Test
  func notYetValidBatches_replacedByANotYetValidBatch_keepsTheFirstAcceptedBatch() {
    let first = makeBatch(validFrom: date(100), createdAt: date(1))
    let waiting = makeBatch(validFrom: date(200), createdAt: date(2))
    let refresh = makeBatch(validFrom: date(300), createdAt: date(3))

    let replaced = CredentialRules.notYetValidBatches(of: [first, waiting], replacedBy: refresh, at: date(10), dateBuffer: 0)

    #expect(replaced.map(\.id) == [waiting.id])
  }

  @Test
  func notYetValidBatches_replacedByAValidBatch_replacesNothing() {
    let first = makeBatch(createdAt: date(1))
    let waiting = makeBatch(validFrom: date(200), createdAt: date(2))
    let refresh = makeBatch(createdAt: date(3))

    #expect(CredentialRules.notYetValidBatches(of: [first, waiting], replacedBy: refresh, at: date(10), dateBuffer: 0).isEmpty)
  }

  @Test
  func presentableBatch_isTheLatestAcceptedBatchWithinItsWindow() {
    let older = makeBatch(validFrom: date(1), validUntil: date(50), createdAt: date(1))
    let latest = makeBatch(validFrom: date(2), validUntil: date(50), createdAt: date(2))
    let pending = makeBatch(transactionId: "pending", createdAt: date(3))

    #expect(CredentialRules.presentableBatch(of: [older, latest, pending], at: date(10), dateBuffer: 0)?.id == latest.id)
  }

  @Test
  func presentableBatch_newestNotYetValid_isTheNewestOlderBatchWithinItsWindow() {
    let expired = makeBatch(validUntil: date(5), createdAt: date(1))
    let open = makeBatch(validUntil: date(50), createdAt: date(2))
    let future = makeBatch(validFrom: date(20), createdAt: date(3))
    let unaccepted = makeBatch(state: .notYetAccepted, createdAt: date(4))

    #expect(CredentialRules.presentableBatch(of: [expired, open, future, unaccepted], at: date(10), dateBuffer: 0)?.id == open.id)
  }

  @Test
  func presentableBatch_newestAcceptedExpired_blocksOlderValidBatches() {
    let olderValid = makeBatch(validUntil: date(50), createdAt: date(1))
    let newestExpired = makeBatch(validUntil: date(5), createdAt: date(2))
    let unaccepted = makeBatch(state: .notYetAccepted, validUntil: date(50), createdAt: date(3))

    #expect(CredentialRules.presentableBatch(of: [olderValid, newestExpired, unaccepted], at: date(10), dateBuffer: 0) == nil)
  }

  @Test
  func presentableBatch_newestStartedExpiredBeforeANotYetValidBatch_blocksOlderValidBatches() {
    let olderValid = makeBatch(validUntil: date(50), createdAt: date(1))
    let expired = makeBatch(validUntil: date(5), createdAt: date(2))
    let future = makeBatch(validFrom: date(20), createdAt: date(3))

    #expect(CredentialRules.presentableBatch(of: [olderValid, expired, future], at: date(10), dateBuffer: 0) == nil)
    #expect(CredentialRules.displayBatch(of: [olderValid, expired, future], at: date(10), dateBuffer: 0)?.id == future.id)
  }

  @Test
  func presentableItem_withoutAnOpenAcceptedIssuedBatch_isNil() {
    #expect(CredentialRules.presentableItem(of: [makeBatch(validUntil: date(5))], at: date(10), dateBuffer: 0) == nil)
    #expect(CredentialRules.presentableItem(of: [makeBatch(validFrom: date(20))], at: date(10), dateBuffer: 0) == nil)
    #expect(CredentialRules.presentableItem(of: [makeBatch(state: .notYetAccepted)], at: date(10), dateBuffer: 0) == nil)
    #expect(CredentialRules.presentableItem(of: [makeBatch(transactionId: "pending")], at: date(10), dateBuffer: 0) == nil)
    #expect(CredentialRules.presentableItem(of: [], at: date(10), dateBuffer: 0) == nil)
  }

  @Test
  func presentableItem_neverFallsBackToAnOlderBatch() {
    let olderValid = makeItem(statusListState: .valid)
    let latestRevoked = makeItem(statusListState: .revoked)
    let older = makeBatch(createdAt: date(1), items: [olderValid])
    let latest = makeBatch(createdAt: date(2), items: [latestRevoked])

    #expect(CredentialRules.presentableItem(of: [older, latest], at: date(10), dateBuffer: 0)?.id == latestRevoked.id)
  }

  @Test
  func presentableItem_onlyPlaceholders_isNil() {
    let batch = makeBatch(items: [makeItem(payload: nil, statusListState: .valid)])

    #expect(CredentialRules.presentableItem(of: [batch], at: date(10), dateBuffer: 0) == nil)
  }

  @Test(arguments: [
    (BatchItemEntity.StatusListState.valid, BatchItemEntity.StatusListState.unknown),
    (.valid, .suspended),
    (.valid, .revoked),
    (.unknown, .suspended),
    (.unknown, .revoked),
    (.suspended, .revoked),
  ])
  func selectedItem_betterTierWinsOverLessPresentedItems(
    better: BatchItemEntity.StatusListState,
    worse: BatchItemEntity.StatusListState)
  {
    let worseItem = makeItem(statusListState: worse, presentationCount: 0)
    let betterItem = makeItem(statusListState: better, presentationCount: 3)

    #expect(CredentialRules.selectedItem(in: makeBatch(items: [worseItem, betterItem]))?.id == betterItem.id)
  }

  @Test
  func selectedItem_withinTheTier_isTheFirstLeastPresentedItem() {
    let first = makeItem(statusListState: .valid, presentationCount: 2)
    let second = makeItem(statusListState: .valid, presentationCount: 1)
    let third = makeItem(statusListState: .valid, presentationCount: 1)

    #expect(CredentialRules.selectedItem(in: makeBatch(items: [first, second, third]))?.id == second.id)
  }

  @Test
  func selectedItem_skipsPlaceholders() {
    let placeholder = makeItem(payload: nil, statusListState: .valid)
    let issued = makeItem(statusListState: .unknown, presentationCount: 4)

    #expect(CredentialRules.selectedItem(in: makeBatch(items: [placeholder, issued]))?.id == issued.id)
  }

  @Test
  func displayBatch_withAPresentableBatch_isThePresentableBatch() {
    let expired = makeBatch(validUntil: date(5), createdAt: date(1))
    let presentable = makeBatch(validUntil: date(50), createdAt: date(2))
    let unaccepted = makeBatch(state: .notYetAccepted, createdAt: date(3))

    #expect(CredentialRules.displayBatch(of: [presentable, expired, unaccepted], at: date(10), dateBuffer: 0)?.id == presentable.id)
  }

  @Test
  func displayBatch_withoutAPresentableBatch_isTheNewestIssuedBatch() {
    let older = makeBatch(validUntil: date(5), createdAt: date(1))
    let unaccepted = makeBatch(state: .notYetAccepted, validUntil: date(5), createdAt: date(2))
    let future = makeBatch(validFrom: date(20), createdAt: date(3))
    let pending = makeBatch(transactionId: "pending", createdAt: date(4))

    #expect(CredentialRules.displayBatch(of: [older, unaccepted, future, pending], at: date(10), dateBuffer: 0)?.id == future.id)
  }

  @Test
  func displayBatch_newestExpiredAndOlderValid_isTheNewestExpiredBatch() {
    let olderValid = makeBatch(validUntil: date(50), createdAt: date(1))
    let newestExpired = makeBatch(validUntil: date(5), createdAt: date(2))

    #expect(CredentialRules.displayBatch(of: [olderValid, newestExpired], at: date(10), dateBuffer: 0)?.id == newestExpired.id)
  }

  @Test
  func displayBatch_newestNotYetValidOverOlderExpired_isTheNewestBatch() {
    let olderExpired = makeBatch(validUntil: date(5), createdAt: date(1))
    let newestFuture = makeBatch(validFrom: date(20), createdAt: date(2))

    #expect(CredentialRules.displayBatch(of: [olderExpired, newestFuture], at: date(10), dateBuffer: 0)?.id == newestFuture.id)
  }

  @Test
  func displayBatch_onlyPendingBatches_isNothing() {
    #expect(CredentialRules.displayBatch(of: [makeBatch(transactionId: "pending")], at: date(10), dateBuffer: 0) == nil)
  }

  @Test
  func olderBatches_areTheIssuedBatchesCreatedBeforeTheDisplayBatch() {
    let older = makeBatch(createdAt: date(1))
    let display = makeBatch(createdAt: date(2))
    let newerUnaccepted = makeBatch(state: .notYetAccepted, createdAt: date(3))

    #expect(CredentialRules.olderBatches(of: [older, display, newerUnaccepted], at: date(10), dateBuffer: 0).map(\.id) == [older.id])
  }

  @Test
  func olderBatches_displayBatchNotStarted_isEmpty() {
    let older = makeBatch(validFrom: date(20), createdAt: date(1))
    let latest = makeBatch(validFrom: date(30), createdAt: date(2))

    #expect(CredentialRules.olderBatches(of: [older, latest], at: date(10), dateBuffer: 0).isEmpty)
  }

  @Test
  func presentableItem_validFromWithinTheDateBuffer_isPresentedAndDisplayed() {
    let older = makeBatch(createdAt: date(1), items: [makeItem(statusListState: .valid)])
    let item = makeItem(statusListState: .valid)
    let batch = makeBatch(validFrom: date(20), createdAt: date(2), items: [item])

    #expect(CredentialRules.presentableItem(of: [older, batch], at: date(10), dateBuffer: 15)?.id == item.id)
    #expect(CredentialRules.displayBatch(of: [older, batch], at: date(10), dateBuffer: 15)?.id == batch.id)
    #expect(CredentialRules.status(of: item, in: batch, businessExpiresAt: nil, at: date(10), dateBuffer: 15) == .valid)
  }

  @Test
  func presentableItem_validFromBeyondTheDateBuffer_isNotPresentable() {
    let item = makeItem(statusListState: .valid)
    let batch = makeBatch(validFrom: date(30), items: [item])

    #expect(CredentialRules.presentableItem(of: [batch], at: date(10), dateBuffer: 15) == nil)
    #expect(CredentialRules.status(of: item, in: batch, businessExpiresAt: nil, at: date(10), dateBuffer: 15) == .notYetValid)
  }

  @Test
  func presentableItem_validFromAtTheDateBufferBoundary_isPresentable() {
    let item = makeItem(statusListState: .valid)
    let batch = makeBatch(validFrom: date(25), items: [item])

    #expect(CredentialRules.presentableItem(of: [batch], at: date(10), dateBuffer: 15)?.id == item.id)
    #expect(CredentialRules.status(of: item, in: batch, businessExpiresAt: nil, at: date(10), dateBuffer: 15) == .valid)
  }

  @Test(arguments: [
    (BatchItemEntity.StatusListState.valid, CredentialStatus.valid),
    (.suspended, .suspended),
    (.revoked, .revoked),
    (.unknown, .unknown),
  ])
  func status_withinValidity_isTheStatusListState(state: BatchItemEntity.StatusListState, expected: CredentialStatus) {
    let batch = makeBatch(validFrom: date(1), validUntil: date(20))

    #expect(CredentialRules.status(of: makeItem(statusListState: state), in: batch, businessExpiresAt: nil, at: date(10), dateBuffer: 0) == expected)
  }

  @Test
  func status_pastValidUntil_isExpiredBeforeRevoked() {
    let batch = makeBatch(validUntil: date(5))

    #expect(CredentialRules.status(of: makeItem(statusListState: .revoked), in: batch, businessExpiresAt: nil, at: date(10), dateBuffer: 0) == .expired)
  }

  @Test
  func status_beforeValidFrom_isRevokedBeforeNotYetValid() {
    let batch = makeBatch(validFrom: date(20))

    #expect(CredentialRules.status(of: makeItem(statusListState: .revoked), in: batch, businessExpiresAt: nil, at: date(10), dateBuffer: 0) == .revoked)
    #expect(CredentialRules.status(of: makeItem(statusListState: .valid), in: batch, businessExpiresAt: nil, at: date(10), dateBuffer: 0) == .notYetValid)
  }

  @Test
  func status_validFromWithinTheDateBuffer_isTheStatusListState() {
    let batch = makeBatch(validFrom: date(12))

    #expect(CredentialRules.status(of: makeItem(statusListState: .valid), in: batch, businessExpiresAt: nil, at: date(10), dateBuffer: 5) == .valid)
  }

  @Test(arguments: [BatchItemEntity.StatusListState.valid, .suspended, .unknown])
  func status_pastBusinessExpiry_isBusinessExpired(state: BatchItemEntity.StatusListState) {
    let batch = makeBatch(validUntil: date(20))

    #expect(CredentialRules.status(of: makeItem(statusListState: state), in: batch, businessExpiresAt: date(5), at: date(10), dateBuffer: 0) == .businessExpired)
  }

  @Test
  func status_beforeBusinessExpiry_isTheStatusListState() {
    let batch = makeBatch(validUntil: date(20))

    #expect(CredentialRules.status(of: makeItem(statusListState: .valid), in: batch, businessExpiresAt: date(15), at: date(10), dateBuffer: 0) == .valid)
  }

  @Test
  func status_pastBusinessExpiry_isExpiredAndRevokedFirst() {
    let expiredBatch = makeBatch(validUntil: date(5))
    let batch = makeBatch(validUntil: date(20))

    #expect(CredentialRules.status(of: makeItem(statusListState: .valid), in: expiredBatch, businessExpiresAt: date(5), at: date(10), dateBuffer: 0) == .expired)
    #expect(CredentialRules.status(of: makeItem(statusListState: .revoked), in: batch, businessExpiresAt: date(5), at: date(10), dateBuffer: 0) == .revoked)
  }

  @Test
  func status_pastBusinessExpiry_isBusinessExpiredBeforeNotYetValid() {
    let batch = makeBatch(validFrom: date(20))

    #expect(CredentialRules.status(of: makeItem(statusListState: .valid), in: batch, businessExpiresAt: date(5), at: date(10), dateBuffer: 0) == .businessExpired)
  }

  @Test
  func businessExpiresAt_undecodablePayload_isNil() {
    #expect(CredentialRules.businessExpiresAt(of: makeBatch(items: [makeItem()])) == nil)
  }

  @Test(arguments: [
    (CredentialStatus.valid, Optional(BatchItemEntity.StatusListState.valid)),
    (.suspended, .suspended),
    (.revoked, .revoked),
    (.expired, nil),
    (.businessExpired, nil),
    (.notYetValid, nil),
    (.unsupported, nil),
    (.unknown, nil),
  ])
  func statusListState_onlyStoresTheStatusListHalf(status: CredentialStatus, expected: BatchItemEntity.StatusListState?) {
    #expect(CredentialRules.statusListState(for: status) == expected)
  }

  @Test(arguments: [
    (BatchEntity.State.notYetAccepted, Int?.some(5), DeferredCredential.ProgressionState.inProgress),
    (.notYetAccepted, nil, .invalid),
    (.issuanceFailed, 5, .issuanceFailed),
    (.walletError, 5, .walletError),
  ])
  func deferredProgressionState_followsTheBatchStateAndInterval(
    state: BatchEntity.State,
    interval: Int?,
    expected: DeferredCredential.ProgressionState)
  {
    let batch = makeBatch(state: state, transactionId: "pending", deferredPollingInterval: interval)

    #expect(CredentialRules.deferredProgressionState(of: batch) == expected)
  }

  @Test(arguments: [
    DeferredCredential.ProgressionState.inProgress,
    .invalid,
    .issuanceFailed,
    .walletError,
  ])
  func batchState_roundTripsTheDeferredProgressionState(state: DeferredCredential.ProgressionState) {
    let batch = makeBatch(
      state: CredentialRules.batchState(for: state),
      transactionId: "pending",
      deferredPollingInterval: state == .invalid ? nil : 5)

    #expect(CredentialRules.deferredProgressionState(of: batch) == state)
  }

  // MARK: Private

  private func makeItem(
    payload: Data? = Data(),
    statusListState: BatchItemEntity.StatusListState = .unknown,
    presentationCount: Int = 0)
    -> BatchItemEntity
  {
    BatchItemEntity.Mock.create(
      payload: payload,
      statusListState: statusListState,
      presentationCount: presentationCount,
      createdAt: Date(timeIntervalSince1970: 0))
  }
}
