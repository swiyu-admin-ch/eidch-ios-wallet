import BITActivity
import BITAnalytics
import BITCore
import BITL10n
import BITNonCompliance
import BITTheming
import FactoryKit
import Foundation

// MARK: - ActivityDetailViewModel

@MainActor
@Observable
class ActivityDetailViewModel: ViewModel {

  // MARK: Lifecycle

  init(_ activityId: UUID) {
    self.activityId = activityId
  }

  // MARK: Internal

  enum Event {
    case onColorSchemeChange(colorScheme: String)
    case nonComplianceReportSent
    case deleteActivity
    case activityDeletionConfirmed
    case clearToast
  }

  private(set) var state = ActivityDetailState.loading
  private(set) var destination: ActivityDetailDestinations?
  var isDeleteConfirmationPresented = false
  var toast: Toast?

  func send(_ event: Event) async {
    switch event {
    case .onColorSchemeChange(let colorScheme):
      await showActivityDetail(for: colorScheme)
    case .nonComplianceReportSent:
      presentNonComplianceReportSent()
    case .deleteActivity:
      presentDeletionConfirmation()
    case .activityDeletionConfirmed:
      await deleteActivity()
    case .clearToast:
      clearToast()
    }
  }

  // MARK: Private

  private let activityId: UUID
  @ObservationIgnored private var activityDetail: ActivityDetail?
  @ObservationIgnored private var colorScheme: String?
  @ObservationIgnored private var isLoading = false

  @ObservationIgnored @Injected(\.getActivityDetailUseCase) private var getActivityDetailUseCase
  @ObservationIgnored @Injected(\.isNonComplianceReportEnabled) private var isNonComplianceReportEnabled
  @ObservationIgnored @Injected(\.deleteActivityUseCase) private var deleteActivityUseCase
  @ObservationIgnored @Injected(\.analytics) private var analytics

  private func showActivityDetail(for colorScheme: String) async {
    self.colorScheme = colorScheme
    if let activityDetail {
      state = .result(ActivityDetailState.Result(activityDetail, colorScheme: colorScheme))
      return
    }
    guard !isLoading else { return }

    isLoading = true
    defer { isLoading = false }
    do {
      let activityDetail = try await getActivityDetailUseCase(activityId)
      self.activityDetail = activityDetail
      destination = makeDestination(for: activityDetail)
      state = .result(ActivityDetailState.Result(activityDetail, colorScheme: self.colorScheme ?? colorScheme))
    } catch {
      state = .error(log(error))
    }
  }

  private func makeDestination(for activityDetail: ActivityDetail) -> ActivityDetailDestinations? {
    guard isNonComplianceReportEnabled else { return nil }

    switch activityDetail.reportEvidence {
    case .presentation(let evidence):
      return .external(.presentationReport(PresentationReportInput(evidence: evidence, actorDisplay: activityDetail.actorDisplay)))
    case .issuance(let evidence):
      return .external(.issuanceReport(IssuanceReportInput(evidence: evidence, actorDisplay: activityDetail.actorDisplay)))
    }
  }

  private func presentNonComplianceReportSent() {
    toast = Toast(L10n.nonComplianceReportSentNotification)
  }

  private func presentDeletionConfirmation() {
    isDeleteConfirmationPresented = true
  }

  private func deleteActivity() async {
    isDeleteConfirmationPresented = false
    do {
      try await deleteActivityUseCase(activityId)
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotDeleteActivity(error: error))
    }
  }

  private func clearToast() {
    toast = nil
  }
}

// MARK: ActivityDetailViewModel.AnalyticsErrorEvent

extension ActivityDetailViewModel {
  enum AnalyticsErrorEvent: AnalyticsErrorEventProtocol {
    func error() -> any Error {
      switch self {
      case .couldNotDeleteActivity(let error):
        error
      }
    }

    case couldNotDeleteActivity(error: Error)
  }
}
