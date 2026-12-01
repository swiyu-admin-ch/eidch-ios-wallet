import BITCore
import BITCredentialShared
import BITL10n
import FactoryKit
import Foundation

// MARK: - IssuanceTypeViewModel

@MainActor
@Observable
final class IssuanceTypeViewModel: ViewModel {

  // MARK: Lifecycle

  init(credentialId: UUID) {
    self.credentialId = credentialId
    super.init()
  }

  // MARK: Internal

  struct BatchViewModel: Hashable {
    let available: Int
    let refreshThreshold: Int

    var isBatchPrivacyWarningVisible: Bool {
      available == 0
    }
  }

  enum IssuanceType: Hashable {
    case single
    case batch(BatchViewModel)
  }

  struct IssuanceDate: Hashable {
    let sectionTitle: String
    let cellTitle: String
    let value: String
  }

  enum State {
    case loading
    case result(type: IssuanceType, issuanceDate: IssuanceDate)
    case error(AppErrorEvent)
  }

  enum NotificationState: Equatable {
    case success
    case failure(AppErrorEvent)
  }

  var state = State.loading
  var notificationState: NotificationState?

  private(set) var isRefreshing = false

  func onAppear() async {
    state = .loading

    do {
      try await prepareCredentialIssuanceSummaryState()
    } catch {
      let errorEvent = log(error)
      state = .error(errorEvent)
    }
  }

  func refreshBatchCredential() async {
    isRefreshing = true
    defer { isRefreshing = false }

    do {
      guard let credential = try await getCredentialUseCase(id: credentialId) as? VerifiableCredential else {
        throw IssuanceTypeViewModelError.invalidCredential
      }

      _ = try await refreshCredentialUseCase(credential)
      try await prepareCredentialIssuanceSummaryState()

      notificationState = .success
    } catch {
      let errorEvent = log(error)
      notificationState = .failure(errorEvent)
    }
  }

  // MARK: Private

  private let credentialId: UUID

  @ObservationIgnored @Injected(\.getCredentialIssuanceSummaryUseCase) private var getCredentialIssuanceSummaryUseCase: GetCredentialIssuanceSummaryUseCaseProtocol
  @ObservationIgnored @Injected(\.getCredentialRefreshThresholdUseCase) private var getCredentialRefreshThresholdUseCase: GetCredentialRefreshThresholdUseCaseProtocol
  @ObservationIgnored @Injected(\.getCredentialUseCase) private var getCredentialUseCase: GetCredentialUseCaseProtocol
  @ObservationIgnored @Injected(\.refreshCredentialUseCase) private var refreshCredentialUseCase: RefreshVerifiableCredentialUseCaseProtocol

  private func issuanceDate(from summary: CredentialIssuanceSummary) -> IssuanceDate {
    if let refreshedAt = summary.refreshedAt {
      IssuanceDate(
        sectionTitle: L10n.credentialLastUpdateSectionTitle,
        cellTitle: L10n.credentialUpdatedOnCellTitle,
        value: refreshedAt.formatted(.numericDateAndTime))
    } else {
      IssuanceDate(
        sectionTitle: L10n.credentialIssuanceSectionTitle,
        cellTitle: L10n.credentialIssuanceDateCellTitle,
        value: summary.issuedAt.formatted(.numericDateAndTime))
    }
  }

  private func type(from summary: CredentialIssuanceSummary) -> IssuanceType {
    if summary.total <= 1 {
      .single
    } else {
      .batch(
        BatchViewModel(
          available: summary.available,
          refreshThreshold: getCredentialRefreshThresholdUseCase(for: summary.total)))
    }
  }

  private func prepareCredentialIssuanceSummaryState() async throws {
    let summary = try await getCredentialIssuanceSummaryUseCase(for: credentialId)
    state = .result(type: type(from: summary), issuanceDate: issuanceDate(from: summary))
  }
}

// MARK: - IssuanceTypeViewModelError

enum IssuanceTypeViewModelError: String, AppError {
  case invalidCredential = "IT000"

  var failureReason: String? {
    switch self {
    case .invalidCredential: "Other credential type than verifiable credential received in issuance type view"
    }
  }
}
