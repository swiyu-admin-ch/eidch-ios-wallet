// swiftlint:disable implicitly_unwrapped_optional force_unwrapping

import FactoryKit
import FactoryTesting
import Spyable
import Testing
@testable import BITAnalytics
@testable import BITInvitation
@testable import BITPresentation
@testable import BITTestingCore

@MainActor
@Suite(.container)
struct ProximityEngagementViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    viewModel = ProximityEngagementViewModel()
  }

  // MARK: Internal

  // MARK: Tests

  @Test
  func initialState() {
    #expect(viewModel.destination == nil)

    guard case .loading = viewModel.state else {
      Issue.record("Expected loading state")
      return
    }
  }

  @Test
  func start_qrCodeEvent_qrCodeState() async {
    startProximityEngagementUseCaseSpy.callAsFunctionQrCodeReturnValue = .just(.qrCode("test-qr"))

    viewModel.start()

    await waitUntil {
      guard case .qrCode(let qrCode) = viewModel.state else { return false }
      #expect(qrCode == "test-qr")
      return true
    }
  }

  @Test
  func start_requestEvent_navigates() async {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSample
    startProximityEngagementUseCaseSpy.callAsFunctionQrCodeReturnValue = .just(.request(context))

    viewModel.start()
    await waitUntil {
      guard case .external(.presentation(let receivedContext)) = viewModel.destination else { return false }
      #expect(receivedContext == context)
      return true
    }
  }

  @Test
  func start_error_showsPopupAndLogs() async {
    let mappedError = InvitationError.invalidQRCode()

    invitationErrorMapperSpy.callAsFunctionReturnValue = mappedError
    startProximityEngagementUseCaseSpy.callAsFunctionQrCodeReturnValue = .fail(TestingError.error)

    viewModel.start()

    await waitUntil {
      guard case .error(let error, let errorCode) = viewModel.state else { return false }
      #expect(error as? InvitationError == mappedError)
      #expect(errorCode.contains(TestingError.error.code))
      #expect(analyticsSpy.logErrorEventCallsCount == 1)
      #expect(analyticsSpy.logErrorEventReceivedErrorEvent?.error() as? TestingError == .error)
      return true
    }
  }

  @Test
  func start_calledTwice_startsOnlyOnce() async {
    startProximityEngagementUseCaseSpy.callAsFunctionQrCodeReturnValue = .just(.qrCode("test"))

    viewModel.start()
    viewModel.start()

    await waitUntil {
      guard case .qrCode(let qrCode) = viewModel.state else { return false }
      #expect(startProximityEngagementUseCaseSpy.callAsFunctionQrCodeCallsCount == 1)
      return true
    }
  }

  @Test
  func staert_cancellationError_isIgnored() async {
    startProximityEngagementUseCaseSpy.callAsFunctionQrCodeReturnValue = .fail(CancellationError())

    viewModel.start()

    await waitUntil {
      guard case .loading = viewModel.state else { return false }
      return true
    }
  }

  @Test
  func closeErrorView_resetsAndRestarts() async {
    invitationErrorMapperSpy.callAsFunctionReturnValue = InvitationError.invalidQRCode(TestingError.error)
    startProximityEngagementUseCaseSpy.callAsFunctionQrCodeReturnValue = .fail(TestingError.error)
    viewModel.start()
    await waitUntil {
      guard case .error = viewModel.state else { return false }
      return true
    }
    startProximityEngagementUseCaseSpy.callAsFunctionQrCodeReturnValue = .just(.qrCode("test-qr"))

    viewModel.closeErrorView()

    await waitUntil {
      guard case .qrCode(let qrCode) = viewModel.state else { return false }
      #expect(qrCode == "test-qr")
      #expect(viewModel.destination == nil)
      #expect(startProximityEngagementUseCaseSpy.callAsFunctionQrCodeCallsCount == 2)
      return true
    }
  }

  // MARK: Private

  private var viewModel: ProximityEngagementViewModel!

  private var startProximityEngagementUseCaseSpy: StartProximityEngagementUseCaseProtocolSpy!
  private var invitationErrorMapperSpy: InvitationErrorMappingSpy!
  private var analyticsSpy: AnalyticsProtocolSpy!

  private mutating func registerMocks() {
    let startProximityEngagementUseCaseSpy = StartProximityEngagementUseCaseProtocolSpy()
    self.startProximityEngagementUseCaseSpy = startProximityEngagementUseCaseSpy

    let invitationErrorMapperSpy = InvitationErrorMappingSpy()
    self.invitationErrorMapperSpy = invitationErrorMapperSpy

    let analyticsSpy = AnalyticsProtocolSpy()
    self.analyticsSpy = analyticsSpy

    Container.shared.startProximityEngagementUseCase.register { startProximityEngagementUseCaseSpy }
    Container.shared.invitationErrorMapper.register { invitationErrorMapperSpy }
    Container.shared.analytics.register { analyticsSpy }
  }
}
