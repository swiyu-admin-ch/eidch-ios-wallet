import BITCore
import Combine
import FactoryKit
import NavigatorUI
import Spyable
import XCTest
@testable import BITActivity
@testable import BITAnalytics
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITL10n
@testable import BITNonCompliance
@testable import BITTestingCore
@testable import BITTheming

// MARK: - CredentialDetailViewModelTests

@MainActor
final class CredentialDetailViewModelTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()
    registerMocks()
    createSuccessState()

    viewModel = CredentialDetailViewModel(mockVerifiableCredential.id, getActivityHistoryEnabledSubject: getActivityHistoryEnabledSubjectUseCaseSpy)
    await deliverPendingHistorySettingValue()
  }

  override func tearDown() async throws {
    Container.shared.reset()
    try await super.tearDown()
  }

  func testInitialState() {
    XCTAssertFalse(viewModel.isCredentialDeleted)
    XCTAssertFalse(viewModel.isDeleteCredentialAlertPresented)
    XCTAssertTrue(viewModel.isLoading)
    XCTAssertTrue(viewModel.activities.isEmpty)
    XCTAssertNil(viewModel.credential)
    XCTAssertNil(viewModel.errorEvent)
    XCTAssertEqual(getActivityHistoryEnabledSubjectUseCaseSpy.callAsFunctionCallsCount, 1)
  }

  func testOnAppear_withVerifiableCredential_updatesCredentialAndViewModel() async {
    await viewModel.onAppear()

    XCTAssertEqual(viewModel.credential as? VerifiableCredential, updatemockVerifiableCredential)
    XCTAssertEqual(viewModel.credentialViewModel?.credential.id, updatemockVerifiableCredential.id)
    XCTAssertEqual(viewModel.credentialViewModel?.credentialDisplay, credentialDisplayMock)
    XCTAssertEqual(viewModel.activities.map(\.id), activitiesMock.map(\.id))
    XCTAssertNil(viewModel.errorEvent)
  }

  func testOnAppear_withDeferredCredential_doNothing() async {
    getCredentialDetailUseCaseSpy.callAsFunctionIdReturnValue = mockDeferredCredential
    viewModel = CredentialDetailViewModel(mockDeferredCredential.id, getActivityHistoryEnabledSubject: getActivityHistoryEnabledSubjectUseCaseSpy)

    await viewModel.onAppear()

    XCTAssertTrue(viewModel.activities.isEmpty)
    XCTAssertNil(viewModel.errorEvent)
    XCTAssertFalse(checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForCalled)
    XCTAssertEqual(getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitCallsCount, 0)
  }

  func testOnAppear_withVerifiableCredential_argumentsPassed() async {
    await viewModel.onAppear()

    XCTAssertEqual(getCredentialDetailUseCaseSpy.callAsFunctionIdReceivedId, mockVerifiableCredential.id)
    XCTAssertEqual(getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitReceivedArguments?.credentialId, mockVerifiableCredential.id)
    XCTAssertEqual(getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitReceivedArguments?.limit, 2)
    XCTAssertEqual(checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForReceivedCredential, mockVerifiableCredential)
    XCTAssertEqual(getCredentialDisplayUseCaseSpy.executeForColorSchemeReceivedArguments?.colorScheme, "")
    XCTAssertEqual(getCredentialDisplayUseCaseSpy.executeForColorSchemeReceivedArguments?.displays, updatemockVerifiableCredential.displays)
  }

  func testOnAppear_refreshesCredentialFromDatabaseBeforeUpdatingStatus() async {
    getCredentialDetailUseCaseSpy.callAsFunctionIdReturnValue = updatemockVerifiableCredential
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForReturnValue = updatemockVerifiableCredential

    await viewModel.onAppear()

    XCTAssertEqual(getCredentialDetailUseCaseSpy.callAsFunctionIdCallsCount, 1)
    XCTAssertEqual(getCredentialDetailUseCaseSpy.callAsFunctionIdReceivedId, mockVerifiableCredential.id)
    XCTAssertEqual(checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForReceivedCredential, updatemockVerifiableCredential)
    XCTAssertEqual(viewModel.credential as? VerifiableCredential, updatemockVerifiableCredential)
    XCTAssertNil(viewModel.errorEvent)
  }

  func testOnAppear_getCredentialThrows_logsAndShowsError() async {
    getCredentialDetailUseCaseSpy.callAsFunctionIdThrowableError = TestingError.error

    await viewModel.onAppear()

    XCTAssertEqual(viewModel.errorEvent?.error() as? TestingError, .error)
    XCTAssertEqual(analytics.logErrorEventCallsCount, 1)
    XCTAssertEqual(analytics.logErrorEventReceivedErrorEvent?.error() as? TestingError, .error)
  }

  func testOnAppear_checkAndUpdateThrows_logsErrorOnly() async {
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForThrowableError = TestingError.error
    await viewModel.onAppear()

    XCTAssertNil(viewModel.errorEvent)
    XCTAssertEqual(analytics.logErrorEventCallsCount, 1)
    assertAnalyticsEvent {
      if case .checkStatusFailed = $0 { true } else { false }
    }
  }

  func testOnRefresh_withVerifiableCredential_updateCredentials() async {
    await viewModel.onAppear()

    await viewModel.refresh()

    XCTAssertEqual(viewModel.credential as? VerifiableCredential, updatemockVerifiableCredential)
    XCTAssertEqual(viewModel.credentialViewModel?.credential.id, updatemockVerifiableCredential.id)
    XCTAssertEqual(viewModel.credentialViewModel?.credentialDisplay, credentialDisplayMock)
    XCTAssertNil(viewModel.errorEvent)
  }

  func testOnRefresh_withDeferredCredential_doNothing() async {
    getCredentialDetailUseCaseSpy.callAsFunctionIdReturnValue = mockDeferredCredential
    viewModel = CredentialDetailViewModel(mockDeferredCredential.id, getActivityHistoryEnabledSubject: getActivityHistoryEnabledSubjectUseCaseSpy)
    await viewModel.onAppear()

    await viewModel.refresh()

    XCTAssertEqual(getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitCallsCount, 0)
    XCTAssertNil(viewModel.errorEvent)
  }

  func testOnRefresh_withVerifiableCredential_argumentsPassed() async {
    await viewModel.onAppear()

    await viewModel.refresh()

    XCTAssertEqual(checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForReceivedCredential, updatemockVerifiableCredential)
    XCTAssertEqual(getCredentialDisplayUseCaseSpy.executeForColorSchemeReceivedArguments?.colorScheme, "")
    XCTAssertEqual(getCredentialDisplayUseCaseSpy.executeForColorSchemeReceivedArguments?.displays, updatemockVerifiableCredential.displays)
  }

  func test_delete_success() async {
    await viewModel.onAppear()

    await viewModel.deleteCredential()

    XCTAssertTrue(viewModel.isCredentialDeleted)
    XCTAssertNil(viewModel.errorEvent)
    XCTAssertEqual(deleteCredentialUseCaseSpy.executeCallsCount, 1)
    XCTAssertEqual(deleteCredentialUseCaseSpy.executeReceivedCredential?.id, updatemockVerifiableCredential.id)
  }

  func test_deleteThrows_logsErrorOnly() async {
    await viewModel.onAppear()
    deleteCredentialUseCaseSpy.executeThrowableError = TestingError.error

    await viewModel.deleteCredential()

    XCTAssertNil(viewModel.errorEvent)
    XCTAssertEqual(analytics.logErrorEventCallsCount, 1)
    assertAnalyticsEvent {
      if case .deleteCredentialError = $0 { true } else { false }
    }
  }

  func testOnAppear_loadsTheCredentialDetailOnce() async {
    let loaded = withClusters([CredentialClaimCluster.Mock.singleLevel], of: mockVerifiableCredential)
    getCredentialDetailUseCaseSpy.callAsFunctionIdReturnValue = loaded
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForClosure = { $0 }

    await viewModel.onAppear()

    XCTAssertEqual(getCredentialDetailUseCaseSpy.callAsFunctionIdCallsCount, 1)
    XCTAssertEqual(viewModel.credential as? VerifiableCredential, loaded)
  }

  func testOnAppear_statusChanged_reloadsTheCredentialDetail() async {
    let reloaded = withClusters([CredentialClaimCluster.Mock.singleLevel], of: Self.withEveryBundleItem(of: mockVerifiableCredential, in: .revoked))
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForClosure = { [getCredentialDetailUseCaseSpy] credential in
      getCredentialDetailUseCaseSpy?.callAsFunctionIdReturnValue = reloaded
      var checked = Self.withEveryBundleItem(of: credential, in: .revoked)
      checked.displays = []
      checked.clusters = []
      return checked
    }

    await viewModel.onAppear()

    XCTAssertEqual(getCredentialDetailUseCaseSpy.callAsFunctionIdCallsCount, 2)
    XCTAssertEqual(viewModel.credential as? VerifiableCredential, reloaded)
  }

  func testOnAppear_presentableItemChanged_reloadsTheCredentialDetail() async {
    let reloaded = withClusters([CredentialClaimCluster.Mock.singleLevel], of: VerifiableCredential.Mock.diploma)
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForClosure = { [getCredentialDetailUseCaseSpy] credential in
      getCredentialDetailUseCaseSpy?.callAsFunctionIdReturnValue = reloaded
      var checked = credential
      checked.nextPresentableBundleItemId = UUID()
      return checked
    }

    await viewModel.onAppear()

    XCTAssertEqual(getCredentialDetailUseCaseSpy.callAsFunctionIdReceivedInvocations, [mockVerifiableCredential.id, mockVerifiableCredential.id])
    XCTAssertEqual(viewModel.credential as? VerifiableCredential, reloaded)
  }

  func testOnAppear_statusChangedAndReloadFails_keepsTheLoadedCredential() async {
    var checked = mockVerifiableCredential
    checked.nextPresentableBundleItemId = UUID()
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForClosure = { [getCredentialDetailUseCaseSpy] _ in
      getCredentialDetailUseCaseSpy?.callAsFunctionIdThrowableError = TestingError.error
      return checked
    }

    await viewModel.onAppear()

    XCTAssertEqual(viewModel.credential as? VerifiableCredential, mockVerifiableCredential)
    XCTAssertNil(viewModel.errorEvent)
  }

  func testHandleCredentialRefreshed_reloadsTheCredentialDetail() async {
    let reloaded = withClusters([CredentialClaimCluster.Mock.singleLevel], of: mockVerifiableCredential)
    getCredentialDetailUseCaseSpy.callAsFunctionIdReturnValue = reloaded

    await viewModel.handleCredentialRefreshed()

    XCTAssertEqual(getCredentialDetailUseCaseSpy.callAsFunctionIdReceivedId, mockVerifiableCredential.id)
    XCTAssertEqual(viewModel.credential as? VerifiableCredential, reloaded)
    XCTAssertEqual(viewModel.toast, Toast(L10n.tkDisplayrefreshNotificationSuccess))
  }

  func testHandleCredentialRefreshed_reloadFails_keepsTheShownCredential() async {
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForClosure = { $0 }
    await viewModel.onAppear()
    getCredentialDetailUseCaseSpy.callAsFunctionIdThrowableError = TestingError.error

    await viewModel.handleCredentialRefreshed()

    XCTAssertEqual(viewModel.credential as? VerifiableCredential, mockVerifiableCredential)
    XCTAssertEqual(viewModel.toast, Toast(L10n.tkDisplayrefreshNotificationSuccess))
  }

  func testHandleNonComplianceReport_submitted_showsToast() {
    viewModel.handleNonComplianceReport(submitted: true)

    XCTAssertEqual(viewModel.toast, Toast(L10n.nonComplianceReportSentNotification))
  }

  func testHandleNonComplianceReport_abandoned_showsNoToast() {
    viewModel.handleNonComplianceReport(submitted: false)

    XCTAssertNil(viewModel.toast)
  }

  func testBatchPrivacyWarningVisible_withExhaustedBatchCredential_returnsTrue() {
    let exhaustedBatchCredential = makeBatchCredential(allBundleItemsPresented: true)

    viewModel.credential = exhaustedBatchCredential

    XCTAssertTrue(viewModel.isBatchPrivacyWarningVisible)
  }

  func testBatchPrivacyWarningVisible_withRemainingUnpresentedBundleItem_returnsFalse() {
    let batchCredential = makeBatchCredential(allBundleItemsPresented: false)

    viewModel.credential = batchCredential

    XCTAssertFalse(viewModel.isBatchPrivacyWarningVisible)
  }

  func testUpdateCredentialViewModel_argumentsPassed() {
    viewModel.credential = mockVerifiableCredential

    viewModel.updateCredentialViewModel(with: themeMock)

    XCTAssertEqual(getCredentialDisplayUseCaseSpy.executeForColorSchemeReceivedArguments?.colorScheme, themeMock)
    XCTAssertEqual(getCredentialDisplayUseCaseSpy.executeForColorSchemeReceivedArguments?.displays, mockVerifiableCredential.displays)
  }

  func testGetActivityHistoryEnabledSubjectReceive_newValue_setsValueAndFetchesActivities() async {
    await viewModel.onAppear()
    let loadsBefore = getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitCallsCount
    let reloaded = expectation(description: "activities reloaded")
    getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitClosure = { _, _ in
      reloaded.fulfill()
      return []
    }

    subjectMock.send(false)

    await fulfillment(of: [reloaded], timeout: 1)
    XCTAssertFalse(viewModel.isActivityHistoryEnabled)
    XCTAssertEqual(getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitCallsCount, loadsBefore + 1)
  }

  func testHistoryChangedWhileAnEarlierLoadRuns_keepsOnlyTheLatestLoad() async {
    let firstLoadStarted = expectation(description: "first load started")
    let latestLoadStarted = expectation(description: "latest load started")
    let (firstLoadRelease, firstLoadReleaser) = AsyncStream<Void>.makeStream()
    getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitClosure = { [getCredentialActivitiesUseCaseSpy, activitiesMock] _, _ in
      guard getCredentialActivitiesUseCaseSpy?.callAsFunctionForLimitCallsCount == 1 else {
        latestLoadStarted.fulfill()
        return []
      }
      firstLoadStarted.fulfill()
      for await _ in firstLoadRelease {}
      return activitiesMock
    }

    let appear = Task { await viewModel.onAppear() }
    await fulfillment(of: [firstLoadStarted], timeout: 1)
    subjectMock.send(false)
    await fulfillment(of: [latestLoadStarted], timeout: 1)
    firstLoadReleaser.finish()
    await appear.value

    XCTAssertEqual(getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitCallsCount, 2)
    XCTAssertTrue(viewModel.activities.isEmpty)
  }

  func testScreenLeftWhileTheActivitiesLoad_keepsThemEmpty() async {
    let loadStarted = expectation(description: "load started")
    let (loadRelease, loadReleaser) = AsyncStream<Void>.makeStream()
    getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitClosure = { [activitiesMock] _, _ in
      loadStarted.fulfill()
      for await _ in loadRelease {}
      return activitiesMock
    }

    let appear = Task { await viewModel.onAppear() }
    await fulfillment(of: [loadStarted], timeout: 1)
    appear.cancel()
    loadReleaser.finish()
    await appear.value

    XCTAssertTrue(viewModel.activities.isEmpty)
  }

  func testWillResignActive_resetsDeleteAlert() async {
    viewModel.isDeleteCredentialAlertPresented = true

    NotificationCenter.default.post(name: UIApplication.willResignActiveNotification, object: nil, userInfo: nil)

    try? await Task.sleep(nanoseconds: 200_000_000)
    XCTAssertFalse(viewModel.isDeleteCredentialAlertPresented)
  }

  func testIssuerReport_whenNonComplianceReportIsDisabled_isUnavailable() async {
    let viewModel = makeViewModel(isNonComplianceReportEnabled: false)

    await viewModel.onAppear()
    let report = await viewModel.issuerReport()

    XCTAssertFalse(viewModel.isIssuerReportAvailable)
    XCTAssertNil(report)
    XCTAssertFalse(credentialRepositorySpy.getIdCalled)
  }

  func testIssuerReport_whenNonComplianceReportIsEnabled_isAvailable() async {
    let viewModel = makeViewModel(isNonComplianceReportEnabled: true)

    await viewModel.onAppear()

    XCTAssertTrue(viewModel.isIssuerReportAvailable)
  }

  func testIssuerReport_forDeferredCredential_isUnavailable() async {
    getCredentialDetailUseCaseSpy.callAsFunctionIdReturnValue = mockDeferredCredential
    let viewModel = makeViewModel(isNonComplianceReportEnabled: true)

    await viewModel.onAppear()
    let report = await viewModel.issuerReport()

    XCTAssertFalse(viewModel.isIssuerReportAvailable)
    XCTAssertNil(report)
  }

  func testIssuerReport_whenNonComplianceReportIsEnabled_forwardsTheCredentialIssuerIdentity() async throws {
    let viewModel = makeViewModel(isNonComplianceReportEnabled: true)

    await viewModel.onAppear()

    let evidence = try await issuerReport(of: viewModel).evidence
    XCTAssertEqual(evidence.issuerDid, updatemockVerifiableCredential.issuer)
    XCTAssertEqual(evidence.issuerUrl, updatemockVerifiableCredential.issuerUrl.absoluteString)
    XCTAssertEqual(evidence.createdAt, updatemockVerifiableCredential.createdAt)
  }

  func testIssuerReport_forwardsTheRetainedIssuerMetadataAndIssuedCredential() async throws {
    var credential = try makeCredential(
      bundleItems: [BundleItem(payload: Data("issued-credential".utf8))],
      issuerDisplays: [CredentialIssuerDisplay(locale: "en", name: "Issuer name", image: Data("logo".utf8))])
    credential.media = [
      CredentialMedia(kind: .issuerMetadata, mimeType: MimeType.jwt.rawValue, data: Data("metadata-jws".utf8)),
      CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data("oca-bundle".utf8)),
    ]
    getCredentialDetailUseCaseSpy.callAsFunctionIdReturnValue = credential
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForClosure = { $0 }
    let viewModel = makeViewModel(isNonComplianceReportEnabled: true)

    await viewModel.onAppear()

    let evidence = try await issuerReport(of: viewModel).evidence
    XCTAssertEqual(evidence.signedMetadataJwt, "metadata-jws")
    XCTAssertEqual(evidence.ocaBundle, "oca-bundle")
    XCTAssertEqual(evidence.issuedCredential, "issued-credential")
  }

  func testIssuerReport_whenTheCredentialRetainedNoIssuerMetadata_leavesItAbsent() async throws {
    let credential = try makeCredential(bundleItems: [], issuerDisplays: [])
    getCredentialDetailUseCaseSpy.callAsFunctionIdReturnValue = credential
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForClosure = { $0 }
    let viewModel = makeViewModel(isNonComplianceReportEnabled: true)

    await viewModel.onAppear()

    let evidence = try await issuerReport(of: viewModel).evidence
    XCTAssertNil(evidence.signedMetadataJwt)
    XCTAssertNil(evidence.ocaBundle)
    XCTAssertNil(evidence.issuedCredential)
  }

  func testIssuerReport_forwardsTheResolvedIssuerDisplayAsTheReportedActor() async throws {
    let credential = try makeCredential(
      bundleItems: [],
      issuerDisplays: [CredentialIssuerDisplay(locale: "en", name: "Issuer name", image: Data("logo".utf8))])
    getCredentialDetailUseCaseSpy.callAsFunctionIdReturnValue = credential
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForClosure = { $0 }
    let viewModel = makeViewModel(isNonComplianceReportEnabled: true)

    await viewModel.onAppear()

    let actor = try await issuerReport(of: viewModel).actor
    XCTAssertEqual(actor?.name, "Issuer name")
    XCTAssertEqual(actor?.image, Data("logo".utf8))
  }

  // MARK: Private

  private let mockVerifiableCredential = VerifiableCredential.Mock.sample
  private let mockDeferredCredential = DeferredCredential.Mock.sample
  private let updatemockVerifiableCredential = CredentialDetailViewModelTests.withEveryBundleItem(of: VerifiableCredential.Mock.sample, in: .revoked)
  private let credentialDisplayMock = CredentialDisplay.Mock.lightEnglish
  private let activitiesMock: [ActivityListItem] = [.Mock.issuance, .Mock.acceptedPresentation]
  private let themeMock = "light"

  // swiftlint:disable implicitly_unwrapped_optional
  private var subjectMock: CurrentValueSubject<Bool, Never>!
  private var viewModel: CredentialDetailViewModel!

  private var analytics: AnalyticsProtocolSpy!
  private var deleteCredentialUseCaseSpy: DeleteCredentialUseCaseProtocolSpy!
  private var credentialRepositorySpy: CredentialRepositoryProtocolSpy!
  private var checkAndUpdateCredentialStatusUseCaseSpy: CheckAndUpdateCredentialStatusUseCaseProtocolSpy!
  private var getCredentialDetailUseCaseSpy: GetCredentialDetailUseCaseProtocolSpy!
  private var getCredentialDisplayUseCaseSpy: GetCredentialDisplayUseCaseProtocolSpy!
  private var getCredentialActivitiesUseCaseSpy: GetCredentialActivitiesUseCaseProtocolSpy!
  private var getActivityHistoryEnabledSubjectUseCaseSpy: GetActivityHistoryEnabledSubjectUseCaseProtocolSpy!

  nonisolated private static func withEveryBundleItem(of credential: VerifiableCredential, in status: CredentialStatus) -> VerifiableCredential {
    var credential = credential
    credential.bundleItems = credential.bundleItems.map { item in
      var item = item
      item.status = status
      return item
    }
    return credential
  }

  // swiftlint:enable implicitly_unwrapped_optional

  private func deliverPendingHistorySettingValue() async {
    await withCheckedContinuation { continuation in
      DispatchQueue.main.async { continuation.resume() }
    }
  }

  private func createSuccessState() {
    getCredentialDetailUseCaseSpy.callAsFunctionIdReturnValue = mockVerifiableCredential
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForClosure = { [getCredentialDetailUseCaseSpy, updatemockVerifiableCredential] _ in
      getCredentialDetailUseCaseSpy?.callAsFunctionIdReturnValue = updatemockVerifiableCredential
      return updatemockVerifiableCredential
    }
    deleteCredentialUseCaseSpy.executeClosure = { _ in }
    getCredentialDisplayUseCaseSpy.executeForColorSchemeReturnValue = credentialDisplayMock
    getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitReturnValue = activitiesMock
    getActivityHistoryEnabledSubjectUseCaseSpy.callAsFunctionReturnValue = subjectMock
  }

  private func registerMocks() {
    subjectMock = CurrentValueSubject(false)
    let analytics = AnalyticsProtocolSpy()
    self.analytics = analytics

    Container.shared.isBatchIssuanceEnabled.register { true }
    Container.shared.analytics.register { analytics }
    let deleteCredentialUseCaseSpy = DeleteCredentialUseCaseProtocolSpy()
    self.deleteCredentialUseCaseSpy = deleteCredentialUseCaseSpy
    let checkAndUpdateCredentialStatusUseCaseSpy = CheckAndUpdateCredentialStatusUseCaseProtocolSpy()
    self.checkAndUpdateCredentialStatusUseCaseSpy = checkAndUpdateCredentialStatusUseCaseSpy
    let getCredentialDetailUseCaseSpy = GetCredentialDetailUseCaseProtocolSpy()
    self.getCredentialDetailUseCaseSpy = getCredentialDetailUseCaseSpy
    let getCredentialDisplayUseCaseSpy = GetCredentialDisplayUseCaseProtocolSpy()
    self.getCredentialDisplayUseCaseSpy = getCredentialDisplayUseCaseSpy
    let getCredentialActivitiesUseCaseSpy = GetCredentialActivitiesUseCaseProtocolSpy()
    self.getCredentialActivitiesUseCaseSpy = getCredentialActivitiesUseCaseSpy
    let getActivityHistoryEnabledSubjectUseCaseSpy = GetActivityHistoryEnabledSubjectUseCaseProtocolSpy()
    self.getActivityHistoryEnabledSubjectUseCaseSpy = getActivityHistoryEnabledSubjectUseCaseSpy
    Container.shared.deleteCredentialUseCase.register { deleteCredentialUseCaseSpy }
    Container.shared.checkAndUpdateCredentialStatusUseCase.register { checkAndUpdateCredentialStatusUseCaseSpy }
    Container.shared.getCredentialDetailUseCase.register { getCredentialDetailUseCaseSpy }
    Container.shared.getCredentialDisplayUseCase.register { getCredentialDisplayUseCaseSpy }
    Container.shared.getCredentialActivitiesUseCase.register { getCredentialActivitiesUseCaseSpy }
    Container.shared.getActivityHistoryEnabledSubjectUseCase.register { getActivityHistoryEnabledSubjectUseCaseSpy }
    let credentialRepositorySpy = CredentialRepositoryProtocolSpy()
    credentialRepositorySpy.getIdReturnValue = mockVerifiableCredential
    self.credentialRepositorySpy = credentialRepositorySpy
    Container.shared.credentialRepository.register { credentialRepositorySpy }
  }

  private func makeViewModel(isNonComplianceReportEnabled: Bool) -> CredentialDetailViewModel {
    Container.shared.isNonComplianceReportEnabled.register { isNonComplianceReportEnabled }
    return CredentialDetailViewModel(mockVerifiableCredential.id, getActivityHistoryEnabledSubject: getActivityHistoryEnabledSubjectUseCaseSpy)
  }

  private func issuerReport(of viewModel: CredentialDetailViewModel) async throws
    -> (evidence: NonComplianceIssuerEvidence, actor: NonComplianceActorDisplay?)
  {
    let report = await viewModel.issuerReport()
    return switch try XCTUnwrap(report) {
    case .nonCompliantIssuerReport(let evidence, let actor): (evidence, actor)
    }
  }

  private func makeCredential(
    bundleItems: [BundleItem],
    issuerDisplays: [CredentialIssuerDisplay])
    throws -> VerifiableCredential
  {
    try VerifiableCredential(
      bundleItems: bundleItems,
      nextPresentableBundleItemId: UUID(),
      format: .vcSdJwt,
      issuerUrl: XCTUnwrap(URL(string: "https://issuer.example.ch")),
      issuer: "did:example:issuer",
      authentication: CredentialAuthentication(accessToken: "accessToken"),
      issuerDisplays: issuerDisplays)
  }

  private func withClusters(_ clusters: [CredentialClaimCluster], of credential: VerifiableCredential) -> VerifiableCredential {
    var credential = credential
    credential.clusters = clusters
    return credential
  }

  private func makeBatchCredential(allBundleItemsPresented: Bool) -> VerifiableCredential {
    var credential = mockVerifiableCredential
    credential.batchData = BatchData(batchSize: 2)
    credential.authentication = CredentialAuthentication(
      accessToken: credential.authentication.accessToken,
      tokenType: credential.authentication.tokenType,
      refreshToken: "refresh-token",
      dpopBinding: credential.authentication.dpopBinding)

    if credential.bundleItems.count == 1 {
      credential.bundleItems.append(BundleItem(payload: Data("second".utf8)))
    }

    credential.bundleItems = credential.bundleItems.enumerated().map { index, item in
      var item = item
      item.presented = allBundleItemsPresented || index == 0
      return item
    }
    credential.nextPresentableBundleItemId = credential.bundleItems.last?.id ?? credential.nextPresentableBundleItemId
    return credential
  }

  private func assertAnalyticsEvent(index: Int = 0, matches predicate: (CredentialDetailViewModel.AnalyticsErrorEvent) -> Bool) {
    guard
      let event = analytics.logErrorEventReceivedInvocations[index] as? CredentialDetailViewModel.AnalyticsErrorEvent
    else {
      return XCTFail("No analytics event")
    }

    XCTAssertTrue(predicate(event))
    XCTAssertEqual(event.error() as? TestingError, .error)
  }
}
