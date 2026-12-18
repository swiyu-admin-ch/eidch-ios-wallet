import BITAnalytics
import BITAppAuth
import BITAppInfo
import BITCore
import BITCredential
import BITCredentialShared
import BITEIDRequest
import BITEIDRequestShared
import BITL10n
import BITNavigation
import BITPushNotification
import BITTheming
import FactoryKit
import SwiftUI

// MARK: - HomeViewModel

@MainActor
@Observable
final class HomeViewModel: ViewModel {

  // MARK: Lifecycle

  override init() {
    super.init()
    requestCasePollingManager.delegate = self
    registerNotificationListeners()
  }

  deinit {
    notificationTasks.forEach { $0.cancel() }
  }

  // MARK: Internal

  enum State {
    case results
    case error(_ errorEvent: AppErrorEvent)
    case empty
  }

  var state = State.results
  var requestCases = [RequestCaseViewState]()
  var credentials = [any CredentialViewModelProtocol]()
  var toast: Toast?
  var destination: HomeDestinations?
  var externalURL: URL?
  var notices = [Notice]()

  func onAppear() async {
    if isUserLoggedInUseCase() {
      await fetchData()
      await checkPushTokenValidity()
    }
  }

  func refresh() async {
    await fetchData()
  }

  func didLogin() async {
    hasCheckedPushToken = false
    await refresh()
    await checkPushTokenValidity()
  }

  func stopRefresh() {
    requestCasePollingManager.stopPolling()
  }

  func dismissNotice(_ notice: Notice) async {
    do {
      try await hideNoticeUseCase(notice.id)
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotGetNotices(error: error))
    }
    await fetchNotices()
  }

  // MARK: Private

  private var colorScheme = String()
  @ObservationIgnored private var hasCheckedPushToken = false
  @ObservationIgnored private var notificationTasks = [Task<Void, Never>]()
  @ObservationIgnored private var fetchDataTask: Task<Void, Never>?
  @ObservationIgnored @Injected(\.getCredentialListUseCase) private var getCredentialListUseCase: GetCredentialListUseCaseProtocol
  @ObservationIgnored @Injected(\.isUserLoggedInUseCase) private var isUserLoggedInUseCase: IsUserLoggedInUseCaseProtocol
  @ObservationIgnored @Injected(\.analytics) private var analytics: AnalyticsProtocol
  @ObservationIgnored @Injected(\.getEIDRequestCaseListUseCase) private var getEIDRequestCaseListUseCase: GetEIDRequestCaseListUseCaseProtocol
  @ObservationIgnored @Injected(\.updateEIDRequestCaseStatusUseCase) private var updateEIDRequestCaseStatusUseCase: UpdateEIDRequestCaseStatusUseCaseProtocol
  @ObservationIgnored @Injected(\.refreshCredentialsUseCase) private var refreshCredentialsUseCase: RefreshCredentialsUseCaseProtocol
  @ObservationIgnored @Injected(\.requestCasePollingManager) private var requestCasePollingManager: RequestCasePollingProtocol
  @ObservationIgnored @Injected(\.updatePushTokenUseCase) private var updatePushTokenUseCase: UpdatePushTokenUseCaseProtocol
  @ObservationIgnored @Injected(\.resetApplicationBadgeUseCase) private var resetApplicationBadgeUseCase: ResetApplicationBadgeUseCaseProtocol
  @ObservationIgnored @Injected(\.getNoticesUseCase) private var getNoticesUseCase: GetNoticesUseCaseProtocol
  @ObservationIgnored @Injected(\.hideNoticeUseCase) private var hideNoticeUseCase: HideNoticeUseCaseProtocol

  private func fetchData() async {
    if let fetchDataTask {
      return await fetchDataTask.value
    }

    let task = Task {
      await withTaskGroup(of: Void.self) { group in
        group.addTask { await self.fetchCredentials() }
        group.addTask { await self.getEIDRequestCases() }
        group.addTask { await self.fetchNotices() }

        await group.waitForAll()
      }

      self.fetchDataTask = nil
    }

    fetchDataTask = task
    await task.value
  }

  private func fetchNotices() async {
    do {
      let notices = try await getNoticesUseCase()
      withAnimation {
        self.notices = notices
      }
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotGetNotices(error: error))
    }
  }

  private func registerNotificationListeners() {
    notificationTasks.append(
      Task { [weak self] in
        for await _ in NotificationCenter.default.notifications(named: .didLogin) {
          await self?.didLogin()
        }
      })
  }

  private func setState(_ newState: State) {
    withAnimation {
      self.state = newState
    }
  }
}

// MARK: - External URL

extension HomeViewModel {
  func didConsumeExternalURL() {
    externalURL = nil
  }
}

// MARK: - Credentials

extension HomeViewModel {

  // MARK: Internal

  func updateCredentialViewModels(with colorScheme: String) {
    self.colorScheme = colorScheme
    credentials = computeViewModels(for: credentials.compactMap { $0.credential as? CredentialProtocol }, with: colorScheme)
  }

  // MARK: Private

  private func fetchCredentials() async {
    do {
      let allCredentials = try await getCredentialListUseCase()
      updateView(with: allCredentials)

      await refreshCredentials()
    } catch {
      let errorEvent = log(error)

      if credentials.isEmpty {
        setState(.error(errorEvent))
      }
    }
  }

  private func refreshCredentials() async {
    do {
      let credentials = try await refreshCredentialsUseCase()
      updateView(with: credentials)
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotRefreshCredentials(error: error))
    }
  }

  private func updateView(with credentials: [any CredentialProtocol]) {
    setState(credentials.isEmpty ? .empty : .results)

    withAnimation {
      self.credentials = computeViewModels(for: credentials, with: colorScheme)
    }
  }

  private func computeViewModels(for credentials: [any CredentialProtocol], with colorScheme: String = String()) -> [any CredentialViewModelProtocol] {
    credentials.compactMap {
      if let verifiableCredential = $0 as? VerifiableCredential {
        return VerifiableCredentialViewModel(credential: verifiableCredential, colorScheme: colorScheme)
      }

      if let deferredCredential = $0 as? DeferredCredential {
        return DeferredCredentialViewModel(credential: deferredCredential, colorScheme: colorScheme)
      }

      return nil
    }
  }
}


extension HomeViewModel {
  private func getEIDRequestCases() async {
    do {
      let temporaryRequestCases = try await getEIDRequestCaseListUseCase()
      updateView(with: temporaryRequestCases)

      await refreshRequestCases()
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotGetEIDRequestCases(error: error))
    }
  }

  private func refreshRequestCases() async {
    do {
      try await updateEIDRequestCaseStatusUseCase.execute(requestCases.map(\.id))
      let requestCases = try await getEIDRequestCaseListUseCase()
      updateView(with: requestCases)
      try await resetApplicationBadgeUseCase()
    } catch {
      // Request cases list is not updated if error
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotRefreshEIDRequestCases(error: error))
    }
  }

  private func updateView(with requestCases: [EIDRequestCase]) {
    withAnimation {
      self.requestCases = requestCases
        .compactMap { try? RequestCaseViewState($0, delegate: self) }
    }
  }

  private func checkPushTokenValidity() async {
    if hasCheckedPushToken {
      return
    }

    do {
      try await updatePushTokenUseCase()
      hasCheckedPushToken = true
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotUpdatePushToken(error: error))
    }
  }
}

// MARK: RequestCaseViewStateDelegate

extension HomeViewModel: RequestCaseViewStateDelegate {
  func didDeleteRequestCase() {
    Task {
      async let requestCases: Void = getEIDRequestCases()
      async let credentials: Void = refreshCredentials()
      _ = await (requestCases, credentials)
    }
  }

  func didStartAutoVerification(caseId: String) {
    destination = .external(.autoVerification(caseId))
  }

  func didUpdateRequestCaseState() {
    Task {
      await refreshRequestCases()
    }
  }

  func didTapObtainConsent(caseId: String) {
    destination = .external(.obtainConsent(caseId))
  }

  func didOpenExternalLink(url: URL) {
    externalURL = url
  }

  func didTapWalletPairing(caseId: String) {
    destination = .external(.walletPairing(caseId))
  }

  func didTapIdentityCheck(caseId: String) {
    destination = .external(.identityCheck(caseId))
  }
}

// MARK: Navigation Checkpoint

extension HomeViewModel {

  // MARK: Internal

  func handleNavigationCheckpoint(state: HomeCheckpointsState?) async {
    if let state {
      switch state {
      case .acceptCredential:
        didSaveCredential()

      case .declineCredential:
        didDeclineCredential()

      case .deletedCredential:
        didDeleteCredential()

      case .nonComplianceReportSent:
        didSendNonComplianceReport()

      case .startRequestCasePolling(let caseId):
        startRequestCasePolling(for: caseId)

      case .refresh:
        break // Do nothing as refresh already called below
      }
    }

    await refresh()
  }

  // MARK: Private

  private func didSaveCredential() {
    toast = Toast(L10n.tkHomeNotificationCredentialAccepted)
  }

  private func didDeclineCredential() {
    toast = Toast(L10n.tkHomeNotificationCredentialDeclined)
  }

  private func didDeleteCredential() {
    toast = Toast(L10n.tkHomeNotificationCredentialDeleted)
  }

  private func didSendNonComplianceReport() {
    toast = Toast(L10n.nonComplianceReportSentNotification)
  }

  private func startRequestCasePolling(for caseId: String) {
    requestCasePollingManager.startPolling(for: caseId)
  }
}

// MARK: @MainActor RequestCasePollingDelegate

extension HomeViewModel: @MainActor RequestCasePollingDelegate {
  func didCompletePolling(with _: EIDRequestStatus.State) {
    Task {
      await refreshRequestCases()
    }
  }
}

// MARK: HomeViewModel.AnalyticsErrorEvent

extension HomeViewModel {
  enum AnalyticsErrorEvent: AnalyticsErrorEventProtocol {
    func error() -> any Error {
      switch self {
      case .couldNotGetEIDRequestCases(let error),
           .couldNotGetNotices(let error),
           .couldNotRefreshCredentials(let error),
           .couldNotRefreshEIDRequestCases(let error),
           .couldNotUpdatePushToken(let error):
        error
      }
    }

    case couldNotRefreshCredentials(error: Error)
    case couldNotGetEIDRequestCases(error: Error)
    case couldNotRefreshEIDRequestCases(error: Error)
    case couldNotUpdatePushToken(error: Error)
    case couldNotGetNotices(error: Error)
  }
}
