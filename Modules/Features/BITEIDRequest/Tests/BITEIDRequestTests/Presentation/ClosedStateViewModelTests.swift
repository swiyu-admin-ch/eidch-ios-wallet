import BITL10n
import FactoryKit
import FactoryTesting
import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared
@testable import BITPushNotification

@Suite(.container) @MainActor
struct ClosedStateViewModelTests {

  // MARK: Lifecycle

  init() throws {
    let delegate = RequestCaseViewStateDelegateSpy()
    let deleteEIDRequestCaseUseCase = DeleteEIDRequestCaseUseCaseProtocolSpy()
    let deletePushIdUseCase = DeletePushIdUseCaseProtocolSpy()

    self.delegate = delegate
    self.deleteEIDRequestCaseUseCase = deleteEIDRequestCaseUseCase
    self.deletePushIdUseCase = deletePushIdUseCase

    Container.shared.deleteEIDRequestCaseUseCase.register { deleteEIDRequestCaseUseCase }
    Container.shared.deletePushIdUseCase.register { deletePushIdUseCase }

    viewModel = try ClosedStateViewModel(requestCase: mockRequestCase, delegate: delegate)
  }

  // MARK: Internal

  @Test
  func notification_describesCompletedRequest() {
    #expect(viewModel.notificationTitle == L10n.eidRequestNotificationClosedTitle(viewModel.fullName))
    #expect(viewModel.notificationContent == L10n.eidRequestNotificationClosedBody)
  }

  @Test
  func primaryAction_deletesClosedRequestCase() async {
    await viewModel.primaryAction()

    #expect(deletePushIdUseCase.callAsFunctionReceivedPushId == mockRequestCase.pushId)
    #expect(deleteEIDRequestCaseUseCase.executeReceivedId == mockRequestCase.id)
    #expect(delegate.didDeleteRequestCaseCalled)
  }

  // MARK: Private

  private let mockRequestCase: EIDRequestCase = .Mock.sampleClosed
  private let delegate: RequestCaseViewStateDelegateSpy
  private let deleteEIDRequestCaseUseCase: DeleteEIDRequestCaseUseCaseProtocolSpy
  private let deletePushIdUseCase: DeletePushIdUseCaseProtocolSpy
  private let viewModel: ClosedStateViewModel
}
