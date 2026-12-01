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
    getCredentialUseCaseSpy.callAsFunctionIdReturnValue = mockDeferredCredential
    viewModel = CredentialDetailViewModel(mockDeferredCredential.id, getActivityHistoryEnabledSubject: getActivityHistoryEnabledSubjectUseCaseSpy)

    await viewModel.onAppear()

    XCTAssertTrue(viewModel.activities.isEmpty)
    XCTAssertNil(viewModel.errorEvent)
    XCTAssertFalse(checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForCalled)
    XCTAssertEqual(getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitCallsCount, 0)
  }

  func testOnAppear_withVerifiableCredential_argumentsPassed() async {
    await viewModel.onAppear()

    XCTAssertEqual(getCredentialUseCaseSpy.callAsFunctionIdReceivedId, mockVerifiableCredential.id)
    XCTAssertEqual(getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitReceivedArguments?.credentialId, mockVerifiableCredential.id)
    XCTAssertEqual(getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitReceivedArguments?.limit, 2)
    XCTAssertEqual(checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForReceivedCredential, mockVerifiableCredential)
    XCTAssertEqual(getCredentialDisplayUseCaseSpy.executeForColorSchemeReceivedArguments?.colorScheme, "")
    XCTAssertEqual(getCredentialDisplayUseCaseSpy.executeForColorSchemeReceivedArguments?.displays, updatemockVerifiableCredential.displays)
  }

  func testOnAppear_refreshesCredentialFromDatabaseBeforeUpdatingStatus() async {
    getCredentialUseCaseSpy.callAsFunctionIdReturnValue = updatemockVerifiableCredential
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForReturnValue = updatemockVerifiableCredential

    await viewModel.onAppear()

    XCTAssertEqual(getCredentialUseCaseSpy.callAsFunctionIdCallsCount, 1)
    XCTAssertEqual(getCredentialUseCaseSpy.callAsFunctionIdReceivedId, mockVerifiableCredential.id)
    XCTAssertEqual(checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForReceivedCredential, updatemockVerifiableCredential)
    XCTAssertEqual(viewModel.credential as? VerifiableCredential, updatemockVerifiableCredential)
    XCTAssertNil(viewModel.errorEvent)
  }

  func testOnAppear_getCredentialThrows_logsAndShowsError() async {
    getCredentialUseCaseSpy.callAsFunctionIdThrowableError = TestingError.error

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
    getCredentialUseCaseSpy.callAsFunctionIdReturnValue = mockDeferredCredential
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

  func testHandleCredentialRefreshed_updatesCredentialAndShowsToast() {
    viewModel.handleCredentialRefreshed(updatemockVerifiableCredential)

    XCTAssertEqual(viewModel.credential as? VerifiableCredential, updatemockVerifiableCredential)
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
    XCTAssertEqual(getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitCallsCount, 1)

    subjectMock.send(false)

    try? await Task.sleep(nanoseconds: 1_000_000)

    XCTAssertFalse(viewModel.isActivityHistoryEnabled)
    XCTAssertEqual(getCredentialActivitiesUseCaseSpy.callAsFunctionForLimitCallsCount, 2)
  }

  func testWillResignActive_resetsDeleteAlert() async {
    viewModel.isDeleteCredentialAlertPresented = true

    NotificationCenter.default.post(name: UIApplication.willResignActiveNotification, object: nil, userInfo: nil)

    try? await Task.sleep(nanoseconds: 200_000_000)
    XCTAssertFalse(viewModel.isDeleteCredentialAlertPresented)
  }

  func testIssuerReport_whenNonComplianceReportIsDisabled_isNil() async {
    let viewModel = makeViewModel(isNonComplianceReportEnabled: false)

    await viewModel.onAppear()

    XCTAssertNil(viewModel.destination)
  }

  func testIssuerReport_whenNonComplianceReportIsEnabled_forwardsTheCredentialIssuerIdentity() async throws {
    let viewModel = makeViewModel(isNonComplianceReportEnabled: true)

    await viewModel.onAppear()

    let evidence = try issuerReport(of: viewModel).evidence
    XCTAssertEqual(evidence.issuerDid, updatemockVerifiableCredential.issuer)
    XCTAssertEqual(evidence.issuerUrl, updatemockVerifiableCredential.issuerUrl.absoluteString)
    XCTAssertEqual(evidence.createdAt, updatemockVerifiableCredential.createdAt)
  }

  func testIssuerReport_forwardsTheRetainedIssuerMetadataAndIssuedCredential() async throws {
    let credential = try makeCredential(
      rawCredentialData: RawCredentialData(rawOIDMetadata: Data("metadata-jws".utf8), rawOcaBundle: Data("oca-bundle".utf8)),
      bundleItems: [BundleItem(payload: Data("issued-credential".utf8))],
      issuerDisplays: [CredentialIssuerDisplay(locale: "en", name: "Issuer name", image: Data("logo".utf8))])
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForReturnValue = credential
    let viewModel = makeViewModel(isNonComplianceReportEnabled: true)

    await viewModel.onAppear()

    let evidence = try issuerReport(of: viewModel).evidence
    XCTAssertEqual(evidence.signedMetadataJwt, "metadata-jws")
    XCTAssertEqual(evidence.ocaBundle, "oca-bundle")
    XCTAssertEqual(evidence.issuedCredential, "issued-credential")
  }

  func testIssuerReport_whenTheCredentialRetainedNoIssuerMetadata_leavesItAbsent() async throws {
    let credential = try makeCredential(rawCredentialData: nil, bundleItems: [], issuerDisplays: [])
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForReturnValue = credential
    let viewModel = makeViewModel(isNonComplianceReportEnabled: true)

    await viewModel.onAppear()

    let evidence = try issuerReport(of: viewModel).evidence
    XCTAssertNil(evidence.signedMetadataJwt)
    XCTAssertNil(evidence.ocaBundle)
    XCTAssertNil(evidence.issuedCredential)
  }

  func testIssuerReport_forwardsTheResolvedIssuerDisplayAsTheReportedActor() async throws {
    let credential = try makeCredential(
      rawCredentialData: nil,
      bundleItems: [],
      issuerDisplays: [CredentialIssuerDisplay(locale: "en", name: "Issuer name", image: Data("logo".utf8))])
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForReturnValue = credential
    let viewModel = makeViewModel(isNonComplianceReportEnabled: true)

    await viewModel.onAppear()

    let actor = try issuerReport(of: viewModel).actor
    XCTAssertEqual(actor?.name, "Issuer name")
    XCTAssertEqual(actor?.image, Data("logo".utf8))
  }

  // MARK: Private

  private let mockVerifiableCredential = VerifiableCredential.Mock.sample
  private let mockDeferredCredential = DeferredCredential.Mock.sample
  private let updatemockVerifiableCredential = VerifiableCredential.Mock.diploma
  private let credentialDisplayMock = CredentialDisplay.Mock.lightEnglish
  private let activitiesMock: [ActivityListItem] = [.Mock.issuance, .Mock.acceptedPresentation]
  private let themeMock = "light"

  // swiftlint:disable implicitly_unwrapped_optional
  private var subjectMock: CurrentValueSubject<Bool, Never>!
  private var viewModel: CredentialDetailViewModel!

  private var analytics: AnalyticsProtocolSpy!
  private var deleteCredentialUseCaseSpy: DeleteCredentialUseCaseProtocolSpy!
  private var checkAndUpdateCredentialStatusUseCaseSpy: CheckAndUpdateCredentialStatusUseCaseProtocolSpy!
  private var getCredentialUseCaseSpy: GetCredentialUseCaseProtocolSpy!
  private var getCredentialDisplayUseCaseSpy: GetCredentialDisplayUseCaseProtocolSpy!
  private var getCredentialActivitiesUseCaseSpy: GetCredentialActivitiesUseCaseProtocolSpy!
  private var getActivityHistoryEnabledSubjectUseCaseSpy: GetActivityHistoryEnabledSubjectUseCaseProtocolSpy!

  // swiftlint:enable implicitly_unwrapped_optional

  private func createSuccessState() {
    getCredentialUseCaseSpy.callAsFunctionIdReturnValue = mockVerifiableCredential
    checkAndUpdateCredentialStatusUseCaseSpy.callAsFunctionForReturnValue = updatemockVerifiableCredential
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
    let getCredentialUseCaseSpy = GetCredentialUseCaseProtocolSpy()
    self.getCredentialUseCaseSpy = getCredentialUseCaseSpy
    let getCredentialDisplayUseCaseSpy = GetCredentialDisplayUseCaseProtocolSpy()
    self.getCredentialDisplayUseCaseSpy = getCredentialDisplayUseCaseSpy
    let getCredentialActivitiesUseCaseSpy = GetCredentialActivitiesUseCaseProtocolSpy()
    self.getCredentialActivitiesUseCaseSpy = getCredentialActivitiesUseCaseSpy
    let getActivityHistoryEnabledSubjectUseCaseSpy = GetActivityHistoryEnabledSubjectUseCaseProtocolSpy()
    self.getActivityHistoryEnabledSubjectUseCaseSpy = getActivityHistoryEnabledSubjectUseCaseSpy
    Container.shared.deleteCredentialUseCase.register { deleteCredentialUseCaseSpy }
    Container.shared.checkAndUpdateCredentialStatusUseCase.register { checkAndUpdateCredentialStatusUseCaseSpy }
    Container.shared.getCredentialUseCase.register { getCredentialUseCaseSpy }
    Container.shared.getCredentialDisplayUseCase.register { getCredentialDisplayUseCaseSpy }
    Container.shared.getCredentialActivitiesUseCase.register { getCredentialActivitiesUseCaseSpy }
    Container.shared.getActivityHistoryEnabledSubjectUseCase.register { getActivityHistoryEnabledSubjectUseCaseSpy }
  }

  private func makeViewModel(isNonComplianceReportEnabled: Bool) -> CredentialDetailViewModel {
    Container.shared.isNonComplianceReportEnabled.register { isNonComplianceReportEnabled }
    return CredentialDetailViewModel(mockVerifiableCredential.id, getActivityHistoryEnabledSubject: getActivityHistoryEnabledSubjectUseCaseSpy)
  }

  private func issuerReport(of viewModel: CredentialDetailViewModel) throws
    -> (evidence: NonComplianceIssuerEvidence, actor: NonComplianceActorDisplay?)
  {
    switch try XCTUnwrap(viewModel.destination) {
    case .nonCompliantIssuerReport(let evidence, let actor): (evidence, actor)
    }
  }

  private func makeCredential(
    rawCredentialData: RawCredentialData?,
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
      rawCredentialData: rawCredentialData,
      issuerDisplays: issuerDisplays)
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
