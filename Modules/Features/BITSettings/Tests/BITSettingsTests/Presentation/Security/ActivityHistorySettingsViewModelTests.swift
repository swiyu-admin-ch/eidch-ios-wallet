// swiftlint:disable implicitly_unwrapped_optional
import Combine
import FactoryKit
import XCTest
@testable import BITActivity
@testable import BITAnalytics
@testable import BITSettings
@testable import BITTestingCore
@testable import BITTheming

@MainActor
class ActivityHistorySettingsViewModelTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()
    registerMocks()
    createSuccessState()
    viewModel = ActivityHistorySettingsViewModel(getActivityHistoryEnabledSubject: getActivityHistoryEnabledSubjectUseCaseSpy)
  }

  override func tearDown() async throws {
    Container.shared.reset()
    try await super.tearDown()
  }

  func testInit_returnsDefaults() {
    XCTAssertEqual(viewModel.isActivityHistoryEnabled, false)
    XCTAssertEqual(viewModel.isConfirmHistoryDisablingAlertPresented, false)
    XCTAssertEqual(viewModel.isConfirmDeletionAlertPresented, false)
    XCTAssertNil(viewModel.toast)

    XCTAssertEqual(getActivityHistoryEnabledSubjectUseCaseSpy.callAsFunctionCallsCount, 1)
  }

  func testToggleActivityHistory_historyEnabled_confirmationIsPresented() async {
    viewModel.isActivityHistoryEnabled = true

    await viewModel.send(.toggleActivityHistory)

    XCTAssertEqual(viewModel.isConfirmHistoryDisablingAlertPresented, true)
    XCTAssertFalse(setActivityHistoryEnabledUseCaseSpy.callAsFunctionCalled)
  }

  func testToggleActivityHistory_historyDisabled_argumentsPassed() async {
    await viewModel.send(.toggleActivityHistory)

    XCTAssertEqual(setActivityHistoryEnabledUseCaseSpy.callAsFunctionReceivedIsEnabled, true)
  }

  func testToggleActivityHistory_enablingThrows_showsErrorToastAndLogs() async {
    setActivityHistoryEnabledUseCaseSpy.callAsFunctionThrowableError = TestingError.error

    await viewModel.send(.toggleActivityHistory)

    XCTAssertEqual(viewModel.isActivityHistoryEnabled, false)
    XCTAssertTrue(viewModel.toast?.message.contains(TestingError.error.code) == true)

    XCTAssertEqual(analyticsSpy.logErrorEventCallsCount, 1)
    XCTAssertEqual(analyticsSpy.logErrorEventReceivedErrorEvent?.error() as? TestingError, .error)
  }

  func testDeleteActivityHistory_confirmationIsPresented() async {
    await viewModel.send(.deleteActivityHistory)

    XCTAssertEqual(viewModel.isConfirmDeletionAlertPresented, true)
    XCTAssertFalse(deleteAllActivitiesUseCaseSpy.callAsFunctionCalled)
  }

  func testConfirmHistoryDisabling_historyEnabled_hidesAlertAndPassesArguments() async {
    viewModel.isConfirmHistoryDisablingAlertPresented = true
    viewModel.isActivityHistoryEnabled = true

    await viewModel.send(.confirmHistoryDisabling)

    XCTAssertEqual(viewModel.isConfirmHistoryDisablingAlertPresented, false)
    XCTAssertEqual(setActivityHistoryEnabledUseCaseSpy.callAsFunctionReceivedIsEnabled, false)
  }

  func testConfirmHistoryDisabling_disablingThrows_showsErrorToastAndLogs() async {
    viewModel.isConfirmHistoryDisablingAlertPresented = true
    viewModel.isActivityHistoryEnabled = true
    setActivityHistoryEnabledUseCaseSpy.callAsFunctionThrowableError = TestingError.error

    await viewModel.send(.confirmHistoryDisabling)

    XCTAssertEqual(viewModel.isConfirmHistoryDisablingAlertPresented, false)
    XCTAssertEqual(viewModel.isActivityHistoryEnabled, true)
    XCTAssertTrue(viewModel.toast?.message.contains(TestingError.error.code) == true)

    XCTAssertEqual(analyticsSpy.logErrorEventCallsCount, 1)
    XCTAssertEqual(analyticsSpy.logErrorEventReceivedErrorEvent?.error() as? TestingError, .error)
  }

  func testConfirmDeletion_deletesActivitiesAndPresentsToast() async {
    viewModel.isConfirmDeletionAlertPresented = true

    await viewModel.send(.confirmDeletion)

    XCTAssertTrue(deleteAllActivitiesUseCaseSpy.callAsFunctionCalled)
    XCTAssertEqual(viewModel.isConfirmDeletionAlertPresented, false)
    XCTAssertNotNil(viewModel.toast)
  }

  func testConfirmDeletion_deletionThrows_showsErrorToastAndLogs() async {
    viewModel.isConfirmDeletionAlertPresented = true
    deleteAllActivitiesUseCaseSpy.callAsFunctionThrowableError = TestingError.error

    await viewModel.send(.confirmDeletion)

    XCTAssertEqual(viewModel.isConfirmDeletionAlertPresented, false)
    XCTAssertTrue(viewModel.toast?.message.contains(TestingError.error.code) == true)

    XCTAssertEqual(analyticsSpy.logErrorEventCallsCount, 1)
    XCTAssertEqual(analyticsSpy.logErrorEventReceivedErrorEvent?.error() as? TestingError, .error)
  }

  func testGetActivityHistoryEnabledSubjectReceive_newValue_setsValue() async {
    subjectMock.send(true)

    try? await Task.sleep(nanoseconds: 1_000_000)

    XCTAssertTrue(viewModel.isActivityHistoryEnabled)
  }

  // MARK: Private

  private var viewModel: ActivityHistorySettingsViewModel!

  private var subjectMock: CurrentValueSubject<Bool, Never>!

  private var getActivityHistoryEnabledSubjectUseCaseSpy: GetActivityHistoryEnabledSubjectUseCaseProtocolSpy!
  private var setActivityHistoryEnabledUseCaseSpy: SetActivityHistoryEnabledUseCaseProtocolSpy!
  private var deleteAllActivitiesUseCaseSpy: DeleteAllActivitiesUseCaseProtocolSpy!
  private var analyticsSpy: AnalyticsProtocolSpy!

  private func registerMocks() {
    subjectMock = CurrentValueSubject(false)
    let getActivityHistoryEnabledSubjectUseCaseSpy = GetActivityHistoryEnabledSubjectUseCaseProtocolSpy()
    self.getActivityHistoryEnabledSubjectUseCaseSpy = getActivityHistoryEnabledSubjectUseCaseSpy
    let setActivityHistoryEnabledUseCaseSpy = SetActivityHistoryEnabledUseCaseProtocolSpy()
    self.setActivityHistoryEnabledUseCaseSpy = setActivityHistoryEnabledUseCaseSpy
    let deleteAllActivitiesUseCaseSpy = DeleteAllActivitiesUseCaseProtocolSpy()
    self.deleteAllActivitiesUseCaseSpy = deleteAllActivitiesUseCaseSpy
    let analyticsSpy = AnalyticsProtocolSpy()
    self.analyticsSpy = analyticsSpy

    Container.shared.getActivityHistoryEnabledSubjectUseCase.register { getActivityHistoryEnabledSubjectUseCaseSpy }
    Container.shared.setActivityHistoryEnabledUseCase.register { setActivityHistoryEnabledUseCaseSpy }
    Container.shared.deleteAllActivitiesUseCase.register { deleteAllActivitiesUseCaseSpy }
    Container.shared.analytics.register { analyticsSpy }
  }

  private func createSuccessState() {
    getActivityHistoryEnabledSubjectUseCaseSpy.callAsFunctionReturnValue = subjectMock
  }
}
