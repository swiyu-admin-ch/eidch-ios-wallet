import BITCore
import FactoryKit
import Foundation
import XCTest
@testable import BITAnalytics
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITL10n
@testable import BITTestingCore

// MARK: - IssuanceTypeViewModelTests

// swiftlint:disable implicitly_unwrapped_optional

@MainActor
final class IssuanceTypeViewModelTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()
    Container.shared.preferredUserLocales.register { ["en-CH"] }

    let getCredentialIssuanceSummaryUseCaseSpy = GetCredentialIssuanceSummaryUseCaseProtocolSpy()
    self.getCredentialIssuanceSummaryUseCaseSpy = getCredentialIssuanceSummaryUseCaseSpy
    Container.shared.getCredentialIssuanceSummaryUseCase.register { getCredentialIssuanceSummaryUseCaseSpy }
    let getCredentialRefreshThresholdUseCaseSpy = GetCredentialRefreshThresholdUseCaseProtocolSpy()
    getCredentialRefreshThresholdUseCaseSpy.callAsFunctionForReturnValue = 1
    Container.shared.getCredentialRefreshThresholdUseCase.register { getCredentialRefreshThresholdUseCaseSpy }
    self.getCredentialRefreshThresholdUseCaseSpy = getCredentialRefreshThresholdUseCaseSpy

    let refreshCredentialUseCaseSpy = RefreshVerifiableCredentialUseCaseProtocolSpy()
    self.refreshCredentialUseCaseSpy = refreshCredentialUseCaseSpy
    Container.shared.refreshCredentialUseCase.register { refreshCredentialUseCaseSpy }
    let analyticsSpy = AnalyticsProtocolSpy()
    self.analyticsSpy = analyticsSpy
    Container.shared.analytics.register { analyticsSpy }

    viewModel = IssuanceTypeViewModel(credentialId: VerifiableCredential.Mock.sample.id)
  }

  override func tearDown() async throws {
    Container.shared.reset()
    try await super.tearDown()
  }

  func testOnAppear_neverRefreshedCredential_showsIssuanceDate() async {
    getCredentialIssuanceSummaryUseCaseSpy.callAsFunctionForReturnValue = CredentialIssuanceSummary(issuedAt: issuedAtMock, available: 1, total: 1)

    await viewModel.onAppear()

    guard case .result(.single, let issuanceDate) = viewModel.state else {
      return XCTFail("Expected result state")
    }

    XCTAssertEqual(issuanceDate.sectionTitle, L10n.credentialIssuanceSectionTitle)
    XCTAssertEqual(issuanceDate.cellTitle, L10n.credentialIssuedOnCellTitle)
    XCTAssertEqual(issuanceDate.value, "04.02.2026 | 15:07")
    XCTAssertEqual(getCredentialIssuanceSummaryUseCaseSpy.callAsFunctionForReceivedCredentialId, VerifiableCredential.Mock.sample.id)
  }

  func testOnAppear_refreshedCredential_showsLastUpdateDate() async {
    getCredentialIssuanceSummaryUseCaseSpy.callAsFunctionForReturnValue = CredentialIssuanceSummary(
      issuedAt: issuedAtMock,
      refreshedAt: refreshedAtMock,
      available: 1,
      total: 1)

    await viewModel.onAppear()

    guard case .result(.single, let issuanceDate) = viewModel.state else {
      return XCTFail("Expected result state")
    }

    XCTAssertEqual(issuanceDate.sectionTitle, L10n.credentialLastUpdateSectionTitle)
    XCTAssertEqual(issuanceDate.cellTitle, L10n.credentialUpdatedOnCellTitle)
    XCTAssertEqual(issuanceDate.value, "09.03.2026 | 08:45")
  }

  func testOnAppear_updatesAvailableBatchCount() async {
    getCredentialIssuanceSummaryUseCaseSpy.callAsFunctionForReturnValue = CredentialIssuanceSummary(
      issuedAt: issuedAtMock,
      available: 0,
      total: 2)

    await viewModel.onAppear()

    guard case .result(.batch(let batchViewModel), _) = viewModel.state else {
      return XCTFail("Expected batch issuance type")
    }

    XCTAssertEqual(batchViewModel.available, 0)
  }

  func testOnAppear_withBatchCredentialUsesRefreshThresholdUseCase() async {
    getCredentialIssuanceSummaryUseCaseSpy.callAsFunctionForReturnValue = CredentialIssuanceSummary(
      issuedAt: issuedAtMock,
      available: 7,
      total: 10)
    getCredentialRefreshThresholdUseCaseSpy.callAsFunctionForReturnValue = 4

    await viewModel.onAppear()

    guard case .result(.batch(let batchViewModel), _) = viewModel.state else {
      return XCTFail("Expected batch issuance type")
    }

    XCTAssertEqual(batchViewModel.available, 7)
    XCTAssertEqual(batchViewModel.refreshThreshold, 4)
    XCTAssertEqual(getCredentialRefreshThresholdUseCaseSpy.callAsFunctionForReceivedBatchSize, 10)
  }

  func testRefreshBatchCredential_success_refreshesCredentialAndSummary() async {
    let credential = VerifiableCredential.Mock.sample
    var refreshedCredential = credential
    refreshedCredential.refreshedAt = refreshedAtMock
    refreshCredentialUseCaseSpy.callAsFunctionCredentialIdReturnValue = refreshedCredential
    getCredentialIssuanceSummaryUseCaseSpy.callAsFunctionForReturnValue = CredentialIssuanceSummary(
      issuedAt: issuedAtMock,
      available: 5,
      total: 10)

    await viewModel.refreshBatchCredential()

    XCTAssertEqual(viewModel.notificationState, .success)
    XCTAssertFalse(viewModel.isRefreshing)
    XCTAssertEqual(refreshCredentialUseCaseSpy.callAsFunctionCredentialIdCallsCount, 1)
    XCTAssertEqual(refreshCredentialUseCaseSpy.callAsFunctionCredentialIdReceivedCredentialId, credential.id)
    XCTAssertFalse(refreshCredentialUseCaseSpy.callAsFunctionUserInitiatedCalled)

    guard case .result(.batch(let batchViewModel), _) = viewModel.state else {
      return XCTFail("Expected batch issuance type")
    }

    XCTAssertEqual(batchViewModel.available, 5)
  }

  func testRefreshBatchCredential_credentialReturnedUnchanged_setsFailureNotification() async {
    refreshCredentialUseCaseSpy.callAsFunctionCredentialIdReturnValue = VerifiableCredential.Mock.sample

    await viewModel.refreshBatchCredential()

    guard case .failure(let errorEvent) = viewModel.notificationState else {
      return XCTFail("Expected failure state")
    }
    XCTAssertEqual(errorEvent.error() as? IssuanceTypeViewModelError, .credentialNotRefreshed)
    XCTAssertFalse(viewModel.isRefreshing)
    XCTAssertEqual(getCredentialIssuanceSummaryUseCaseSpy.callAsFunctionForCallsCount, 0)
  }

  func testRefreshBatchCredential_refreshFails_setsFailureNotification() async {
    refreshCredentialUseCaseSpy.callAsFunctionCredentialIdThrowableError = TestingError.error

    await viewModel.refreshBatchCredential()

    guard case .failure(let errorEvent) = viewModel.notificationState else {
      return XCTFail("Expected failure state")
    }
    XCTAssertEqual(errorEvent.error() as? TestingError, .error)
    XCTAssertFalse(viewModel.isRefreshing)
    XCTAssertEqual(getCredentialIssuanceSummaryUseCaseSpy.callAsFunctionForCallsCount, 0)
    XCTAssertEqual(analyticsSpy.logErrorEventCallsCount, 1)
    XCTAssertEqual(analyticsSpy.logErrorEventReceivedErrorEvent?.error() as? TestingError, .error)
  }

  func testRefreshBatchCredential_summaryFails_setsFailureNotification() async {
    var refreshedCredential = VerifiableCredential.Mock.sample
    refreshedCredential.refreshedAt = refreshedAtMock
    refreshCredentialUseCaseSpy.callAsFunctionCredentialIdReturnValue = refreshedCredential
    getCredentialIssuanceSummaryUseCaseSpy.callAsFunctionForThrowableError = TestingError.error

    await viewModel.refreshBatchCredential()

    guard case .failure(let errorEvent) = viewModel.notificationState else {
      return XCTFail("Expected failure state")
    }
    XCTAssertEqual(errorEvent.error() as? TestingError, .error)
    XCTAssertFalse(viewModel.isRefreshing)
    XCTAssertEqual(refreshCredentialUseCaseSpy.callAsFunctionCredentialIdCallsCount, 1)
    XCTAssertEqual(analyticsSpy.logErrorEventCallsCount, 1)
    XCTAssertEqual(analyticsSpy.logErrorEventReceivedErrorEvent?.error() as? TestingError, .error)
  }

  // MARK: Private

  private var getCredentialIssuanceSummaryUseCaseSpy: GetCredentialIssuanceSummaryUseCaseProtocolSpy!
  private var getCredentialRefreshThresholdUseCaseSpy: GetCredentialRefreshThresholdUseCaseProtocolSpy!
  private var refreshCredentialUseCaseSpy: RefreshVerifiableCredentialUseCaseProtocolSpy!
  private var analyticsSpy: AnalyticsProtocolSpy!
  private var viewModel: IssuanceTypeViewModel!

  private var issuedAtMock: Date {
    date(year: 2026, month: 2, day: 4, hour: 15, minute: 7)
  }

  private var refreshedAtMock: Date {
    date(year: 2026, month: 3, day: 9, hour: 8, minute: 45)
  }

  private func date(year: Int, month: Int, day: Int, hour: Int, minute: Int) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .current

    guard let date = calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)) else {
      fatalError("Test dates should be valid")
    }

    return date
  }
}
