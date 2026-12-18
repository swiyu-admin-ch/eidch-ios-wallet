import BITActivity
import BITAnalytics
import BITCore
import BITCredentialShared
import BITL10n
import BITNonCompliance
import BITTheming
import Combine
import FactoryKit
import Foundation
import NavigatorUI
import SwiftUI
import UIKit

// MARK: - CredentialDetailViewModel

@MainActor
@Observable
class CredentialDetailViewModel: ViewModel {

  // MARK: Lifecycle

  init(_ credentialId: UUID, getActivityHistoryEnabledSubject: GetActivityHistoryEnabledSubjectUseCaseProtocol) {
    self.credentialId = credentialId
    super.init()
    configureObservers(getActivityHistoryEnabledSubject: getActivityHistoryEnabledSubject)
    updateCredentialViewModel(with: colorScheme)
  }

  // MARK: Internal

  enum AnalyticsErrorEvent: AnalyticsErrorEventProtocol {
    case checkStatusFailed(_ error: Error)
    case deleteCredentialError(_ error: Error)

    func error() -> any Error {
      switch self {
      case .checkStatusFailed(let error),
           .deleteCredentialError(let error):
        error
      }
    }
  }

  var credentialViewModel: (any CredentialViewModelProtocol & CredentialCardViewModelProtocol)?
  var isDeleteCredentialAlertPresented = false
  var isCredentialDeleted = false
  var isLoading = true
  var errorEvent: AppErrorEvent?
  var toast: Toast?
  var activities = [ActivityCellViewModel]()
  var isActivityHistoryEnabled = true

  var credential: CredentialProtocol? {
    didSet {
      updateCredentialViewModel(with: colorScheme)
    }
  }

  var isIssuerReportAvailable: Bool {
    isNonComplianceReportEnabled && credential is VerifiableCredential
  }

  var isBatchPrivacyWarningVisible: Bool {
    credentialViewModel?.isBatchPrivacyWarningVisible ?? false
  }

  func deleteCredential() async {
    guard let credential else { return }

    do {
      try await deleteCredentialUseCase.execute(credential)
      isCredentialDeleted = true
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.deleteCredentialError(error))
    }
  }

  func onAppear() async {
    isLoading = credential == nil
    guard await fetchCredential() else { return }

    await fetchActivities()
    await updateCredentialStatus()
    isLoading = false
  }

  func refresh() async {
    await updateCredentialStatus()
  }

  func updateCredentialViewModel(with colorScheme: String) {
    self.colorScheme = colorScheme

    guard let credential else {
      credentialViewModel = nil
      return
    }

    credentialViewModel = switch credential {
    case let verifiableCredential as VerifiableCredential:
      VerifiableCredentialViewModel(credential: verifiableCredential, colorScheme: colorScheme)
    case let deferredCredential as DeferredCredential:
      DeferredCredentialViewModel(credential: deferredCredential, colorScheme: colorScheme)
    default: nil
    }
  }

  func issuerReport() async -> CredentialExternalDestinations? {
    guard isNonComplianceReportEnabled, let credential = credential as? VerifiableCredential else { return nil }

    let evidence = NonComplianceIssuerEvidence(credential: credential)
    return .nonCompliantIssuerReport(
      evidence: evidence,
      actor: credential.issuerDisplays.findActorDisplayWithFallback().map { NonComplianceActorDisplay(name: $0.name, image: $0.image) })
  }

  func handleCredentialRefreshed() async {
    await reloadCredential()
    toast = Toast(L10n.tkDisplayrefreshNotificationSuccess)
  }

  func handleNonComplianceReport(submitted: Bool) {
    guard submitted else { return }
    toast = Toast(L10n.nonComplianceReportSentNotification)
  }

  // MARK: Private

  private let credentialId: UUID
  private var colorScheme = String()

  @ObservationIgnored @Injected(\.analytics) private var analytics: AnalyticsProtocol
  @ObservationIgnored @Injected(\.isNonComplianceReportEnabled) private var isNonComplianceReportEnabled: Bool
  @ObservationIgnored @Injected(\.deleteCredentialUseCase) private var deleteCredentialUseCase: DeleteCredentialUseCaseProtocol
  @ObservationIgnored @Injected(\.checkAndUpdateCredentialStatusUseCase) private var checkAndUpdateCredentialStatusUseCase: CheckAndUpdateCredentialStatusUseCaseProtocol
  @ObservationIgnored @Injected(\.getCredentialDetailUseCase) private var getCredentialDetailUseCase
  @ObservationIgnored @Injected(\.getCredentialActivitiesUseCase) private var getCredentialActivitiesUseCase

  @ObservationIgnored private var cancellables = Set<AnyCancellable>()
  @ObservationIgnored private var latestActivitiesLoadId = UUID()

  private func fetchCredential() async -> Bool {
    do {
      errorEvent = nil
      try await loadCredential()
      return true
    } catch {
      isLoading = false
      errorEvent = log(error)
      return false
    }
  }

  private func fetchActivities() async {
    guard let credential, let verifiableCredential = credential as? VerifiableCredential else {
      return
    }

    let loadId = UUID()
    latestActivitiesLoadId = loadId
    guard
      let activities = try? await getCredentialActivitiesUseCase(for: verifiableCredential.id, limit: 2),
      !Task.isCancelled,
      loadId == latestActivitiesLoadId
    else { return }
    withAnimation {
      self.activities = activities.map(ActivityCellViewModel.init)
    }
  }

  private func updateCredentialStatus() async {
    guard let credential, let verifiableCredential = credential as? VerifiableCredential else {
      return
    }

    let checkedCredential: VerifiableCredential
    do {
      checkedCredential = try await checkAndUpdateCredentialStatusUseCase(for: verifiableCredential)
    } catch {
      return analytics.log(errorEvent: AnalyticsErrorEvent.checkStatusFailed(error))
    }
    guard checkedCredential != verifiableCredential else { return }
    await reloadCredential()
  }

  private func loadCredential() async throws {
    credential = try await getCredentialDetailUseCase(id: credentialId)
  }

  private func reloadCredential() async {
    try? await loadCredential()
  }

  private func configureObservers(getActivityHistoryEnabledSubject: GetActivityHistoryEnabledSubjectUseCaseProtocol) {
    NotificationCenter.default.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { _ in
      Task { @MainActor [weak self] in
        self?.isDeleteCredentialAlertPresented = false
      }
    }
    getActivityHistoryEnabledSubject()
      .receive(on: DispatchQueue.main)
      .sink(receiveValue: { [weak self] in
        self?.isActivityHistoryEnabled = $0
        Task { @MainActor [weak self] in
          await self?.fetchActivities()
        }
      }).store(in: &cancellables)
  }
}
