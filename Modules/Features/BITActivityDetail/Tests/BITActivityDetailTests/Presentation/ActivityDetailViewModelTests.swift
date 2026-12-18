import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity
@testable import BITActivityDetail
@testable import BITAnalytics
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITL10n
@testable import BITNonCompliance
@testable import BITTestingCore
@testable import BITTheming

// MARK: - ActivityDetailViewModelTests

@MainActor
@Suite(.container)
struct ActivityDetailViewModelTests {

  // MARK: Lifecycle

  init() {
    let getActivityDetailUseCaseSpy = GetActivityDetailUseCaseProtocolSpy()
    let deleteActivityUseCaseSpy = DeleteActivityUseCaseProtocolSpy()
    let analyticsSpy = AnalyticsProtocolSpy()
    getActivityDetailUseCaseSpy.callAsFunctionReturnValue = Self.activityDetailMock
    Container.shared.getActivityDetailUseCase.register { getActivityDetailUseCaseSpy }
    Container.shared.deleteActivityUseCase.register { deleteActivityUseCaseSpy }
    Container.shared.analytics.register { analyticsSpy }
    Container.shared.isNonComplianceReportEnabled.register { true }

    self.getActivityDetailUseCaseSpy = getActivityDetailUseCaseSpy
    self.deleteActivityUseCaseSpy = deleteActivityUseCaseSpy
    self.analyticsSpy = analyticsSpy
    viewModel = ActivityDetailViewModel(activityIdMock)
  }

  // MARK: Internal

  @Test
  func onColorScheme_success_stateIsResult() async throws {
    await viewModel.send(.onColorSchemeChange(colorScheme: colorSchemeMock))

    let result = try #require(viewModel.state.result)
    #expect(result.activity.id == Self.activityDetailMock.id)
    #expect(result.credential.name == Self.activityDetailMock.credential.displays.first?.name)
    #expect(result.credential.clusters.count == 1)
    #expect(result.actor.viewModel.name == Self.activityDetailMock.actorDisplay?.name)
    #expect(result.actor.isReportAllowed)
  }

  @Test
  func onColorScheme_checkAppActor_reportActorNotAllowed() async throws {
    getActivityDetailUseCaseSpy.callAsFunctionReturnValue = ActivityDetail.Mock.make(actorTrust: .trustedCheckApp)

    await viewModel.send(.onColorSchemeChange(colorScheme: colorSchemeMock))

    let result = try #require(viewModel.state.result)
    #expect(!result.actor.isReportAllowed)
  }

  @Test
  func onColorScheme_success_passesArguments() async {
    await viewModel.send(.onColorSchemeChange(colorScheme: colorSchemeMock))

    #expect(getActivityDetailUseCaseSpy.callAsFunctionReceivedActivityId == activityIdMock)
  }

  @Test
  func onColorScheme_useCaseThrowsError_stateIsError() async {
    getActivityDetailUseCaseSpy.callAsFunctionThrowableError = TestingError.error

    await viewModel.send(.onColorSchemeChange(colorScheme: colorSchemeMock))

    guard case .error(let event) = viewModel.state else {
      Issue.record("Expected error state")
      return
    }
    #expect(event.error() as? TestingError == .error)
  }

  @Test
  func onColorScheme_useCaseThrowsError_logsTheErrorOnce() async {
    getActivityDetailUseCaseSpy.callAsFunctionThrowableError = TestingError.error

    await viewModel.send(.onColorSchemeChange(colorScheme: colorSchemeMock))

    #expect(analyticsSpy.logErrorEventCallsCount == 1)
  }

  @Test
  func onColorScheme_afterAFailure_loadsAgain() async {
    getActivityDetailUseCaseSpy.callAsFunctionThrowableError = TestingError.error
    await viewModel.send(.onColorSchemeChange(colorScheme: "light"))
    getActivityDetailUseCaseSpy.callAsFunctionThrowableError = nil

    await viewModel.send(.onColorSchemeChange(colorScheme: "dark"))

    #expect(getActivityDetailUseCaseSpy.callAsFunctionCallsCount == 2)
    #expect(viewModel.state.result != nil)
  }

  @Test
  func onColorScheme_changesAgain_remapsWithoutLoadingAgain() async throws {
    await viewModel.send(.onColorSchemeChange(colorScheme: "light"))
    let lightResult = try #require(viewModel.state.result)

    await viewModel.send(.onColorSchemeChange(colorScheme: "dark"))

    let darkResult = try #require(viewModel.state.result)
    #expect(getActivityDetailUseCaseSpy.callAsFunctionCallsCount == 1)
    #expect(darkResult.credential == ActivityCredentialViewModel(detail: Self.activityDetailMock, colorScheme: "dark"))
    #expect(lightResult.credential == ActivityCredentialViewModel(detail: Self.activityDetailMock, colorScheme: "light"))
  }

  @Test
  func onColorScheme_issuanceEvidence_resolvesIssuanceReportDestination() async {
    await viewModel.send(.onColorSchemeChange(colorScheme: colorSchemeMock))

    guard case .external(.issuanceReport(let input)) = viewModel.destination else {
      Issue.record("Expected an issuance report destination")
      return
    }
    #expect(Self.activityDetailMock.reportEvidence == .issuance(input.evidence))
    #expect(input.actorName == Self.activityDetailMock.actorDisplay?.name)
    #expect(input.actorImage == Self.activityDetailMock.actorDisplay?.image)
  }

  @Test
  func onColorScheme_presentationEvidence_resolvesPresentationReportDestination() async {
    getActivityDetailUseCaseSpy.callAsFunctionReturnValue = ActivityDetail.Mock.make(
      actorTrust: .trusted,
      reportEvidence: .presentation(PresentationActivityEvidence.Mock.default))

    await viewModel.send(.onColorSchemeChange(colorScheme: colorSchemeMock))

    guard case .external(.presentationReport(let input)) = viewModel.destination else {
      Issue.record("Expected a presentation report destination")
      return
    }
    #expect(input.evidence == PresentationActivityEvidence.Mock.default)
  }

  @Test
  func onColorScheme_reportDisabled_resolvesNoReportDestination() async {
    Container.shared.isNonComplianceReportEnabled.register { false }
    let viewModel = ActivityDetailViewModel(activityIdMock)

    await viewModel.send(.onColorSchemeChange(colorScheme: colorSchemeMock))

    #expect(viewModel.destination == nil)
  }

  @Test
  func deleteActivity_deleteConfirmationPresented() async {
    #expect(!viewModel.isDeleteConfirmationPresented)

    await viewModel.send(.deleteActivity)

    #expect(viewModel.isDeleteConfirmationPresented)
  }

  @Test
  func activityDeletionConfirmed_success_hidesDeleteConfirmation() async {
    viewModel.isDeleteConfirmationPresented = true

    await viewModel.send(.activityDeletionConfirmed)

    #expect(!viewModel.isDeleteConfirmationPresented)
    #expect(deleteActivityUseCaseSpy.callAsFunctionCallsCount == 1)
    #expect(deleteActivityUseCaseSpy.callAsFunctionReceivedActivityId == activityIdMock)
  }

  @Test
  func activityDeletionConfirmed_useCaseThrowsError_logsErrorOnly() async {
    viewModel.isDeleteConfirmationPresented = true
    deleteActivityUseCaseSpy.callAsFunctionThrowableError = TestingError.error

    await viewModel.send(.activityDeletionConfirmed)

    #expect(!viewModel.isDeleteConfirmationPresented)
    guard
      case .couldNotDeleteActivity(let error) = analyticsSpy.logErrorEventReceivedErrorEvent as? ActivityDetailViewModel.AnalyticsErrorEvent,
      error as? TestingError == TestingError.error
    else {
      Issue.record("Wrong error event")
      return
    }
  }

  @Test
  func nonComplianceReportSent_setsToast() async {
    #expect(viewModel.toast == nil)

    await viewModel.send(.nonComplianceReportSent)

    #expect(viewModel.toast != nil)
  }

  @Test
  func clearToast_resetsToastState() async {
    viewModel.toast = Toast("test")

    await viewModel.send(.clearToast)

    #expect(viewModel.toast == nil)
  }

  // MARK: Private

  private static let activityDetailMock = ActivityDetail.Mock.trustedIssuance

  private let colorSchemeMock = "colorScheme"
  private let activityIdMock = UUID()

  private let getActivityDetailUseCaseSpy: GetActivityDetailUseCaseProtocolSpy
  private let deleteActivityUseCaseSpy: DeleteActivityUseCaseProtocolSpy
  private let analyticsSpy: AnalyticsProtocolSpy
  private let viewModel: ActivityDetailViewModel
}

extension ActivityDetailState {
  fileprivate var result: Result? {
    guard case .result(let result) = self else { return nil }
    return result
  }
}
