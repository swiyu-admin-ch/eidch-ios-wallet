// swiftlint:disable force_unwrapping implicitly_unwrapped_optional
import BITJWT
import FactoryKit
import FactoryTesting
import Foundation
import NavigatorUI
import Observation
import Testing
@testable import BITAnalytics
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITInvitation
@testable import BITOpenID
@testable import BITPresentation
@testable import BITSdJWT
@testable import BITTestingCore
@testable import BITTheming

// MARK: - InvitationProcessingViewModelTests

@MainActor
@Suite(.container)
struct InvitationProcessingViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    viewModel = InvitationProcessingViewModel(url: Self.url, origin: .deeplink)
  }

  // MARK: Internal

  @Test
  func withInitialData() {
    #expect(viewModel.error == nil)
    #expect(viewModel.errorCode == nil)
    #expect(viewModel.destination == nil)
    #expect(viewModel.bluetoothPermissionStatus == nil)
    #expect(!viewModel.hasLeft)
    #expect(!processInvitationUseCase.callAsFunctionUrlCalled)
    #expect(!processProximityEngagementUseCase.callAsFunctionUrlCalled)
  }

  @Test
  func onAppear_credentialOffer_issuesAndOpensOfferWithTrust() async {
    let context = CredentialIssuanceContext.Mock.sample
    let credential = VerifiableCredential.Mock.sample
    processInvitationUseCase.callAsFunctionUrlReturnValue = .credentialOffer(context)
    issueCredentialUseCase.callAsFunctionContextTransactionCodeReturnValue = .credential(credential)

    await viewModel.onAppear()

    #expect(viewModel.error == nil)
    #expect(!viewModel.hasLeft)
    #expect(issueCredentialUseCase.callAsFunctionContextTransactionCodeCallsCount == 1)
    #expect(issueCredentialUseCase.callAsFunctionContextTransactionCodeReceivedArguments?.transactionCode == nil)
    switch viewModel.destination {
    case .offer(let receivedCredential):
      #expect(receivedCredential.id == credential.id)
    default:
      Issue.record("Expected credential offer destination")
    }
  }

  @Test
  func onAppear_credentialOfferWithoutPreparedTrust_opensOfferWithoutTrust() async {
    let credential = VerifiableCredential.Mock.sample
    processInvitationUseCase.callAsFunctionUrlReturnValue = .credentialOffer(CredentialIssuanceContext.Mock.sample)
    issueCredentialUseCase.callAsFunctionContextTransactionCodeReturnValue = .credential(credential)

    await viewModel.onAppear()

    switch viewModel.destination {
    case .offer(let receivedCredential):
      #expect(receivedCredential.id == credential.id)
    default:
      Issue.record("Expected credential offer destination")
    }
  }

  @Test(arguments: [InvitationOrigin.scan, .deeplink])
  func onAppear_deferredCredential_returnsHome(origin: InvitationOrigin) async {
    let viewModel = InvitationProcessingViewModel(url: Self.url, origin: origin)
    processInvitationUseCase.callAsFunctionUrlReturnValue = .credentialOffer(CredentialIssuanceContext.Mock.sample)
    issueCredentialUseCase.callAsFunctionContextTransactionCodeReturnValue = .deferred

    await viewModel.onAppear()

    #expect(viewModel.isDeferredCredentialSaved)
    #expect(viewModel.destination == nil)
    #expect(viewModel.error == nil)
  }

  @Test
  func onAppear_issuanceThrows_showsError() async {
    processInvitationUseCase.callAsFunctionUrlReturnValue = .credentialOffer(CredentialIssuanceContext.Mock.sample)
    issueCredentialUseCase.callAsFunctionContextTransactionCodeThrowableError = TestingError.error

    await viewModel.onAppear()

    #expect(viewModel.error as? InvitationError == .invalidQRCode())
    #expect(viewModel.destination == nil)
    #expect(analytics.logErrorEventCallsCount == 1)
  }

  @Test
  func onAppear_cancelledDuringIssuance_ignoresResult() async {
    processInvitationUseCase.callAsFunctionUrlReturnValue = .credentialOffer(CredentialIssuanceContext.Mock.sample)
    issueCredentialUseCase.callAsFunctionContextTransactionCodeClosure = { [viewModel] _, _ in
      viewModel?.close()
      return .credential(VerifiableCredential.Mock.sample)
    }

    await viewModel.onAppear()

    #expect(issueCredentialUseCase.callAsFunctionContextTransactionCodeCallsCount == 1)
    #expect(viewModel.destination == nil)
    #expect(viewModel.error == nil)
    #expect(viewModel.isNavigationCloseTriggered)
  }

  @Test
  func onAppear_credentialOfferWithTransactionCode_opensTransactionCodeSheetWithoutIssuing() async {
    let transactionCode = TransactionCode(length: 6)
    let context = CredentialIssuanceContext.Mock.sample(requiredTransactionCode: transactionCode)
    processInvitationUseCase.callAsFunctionUrlReturnValue = .credentialOffer(context)

    await viewModel.onAppear()

    #expect(!issueCredentialUseCase.callAsFunctionContextTransactionCodeCalled)
    #expect(viewModel.error == nil)
    #expect(!viewModel.hasLeft)
    switch viewModel.destination {
    case .transactionCode(let receivedContext, let receivedTransactionCode, _):
      #expect(receivedContext == context)
      #expect(receivedTransactionCode == transactionCode)
    default:
      Issue.record("Expected transaction code destination")
    }
  }

  @Test
  func transactionCodeIssued_opensOffer() async throws {
    let credential = VerifiableCredential.Mock.sample
    let onCompletion = try await openTransactionCodeSheet()

    onCompletion(.issued(.credential(credential)))

    #expect(viewModel.error == nil)
    switch viewModel.destination {
    case .offer(let receivedCredential):
      #expect(receivedCredential.id == credential.id)
    default:
      Issue.record("Expected credential offer destination")
    }
  }

  @Test
  func transactionCodeIssuedDeferred_returnsHome() async throws {
    let onCompletion = try await openTransactionCodeSheet()

    onCompletion(.issued(.deferred))

    #expect(viewModel.isDeferredCredentialSaved)
  }

  @Test
  func transactionCodeFailed_showsError() async throws {
    let onCompletion = try await openTransactionCodeSheet()

    onCompletion(.failed(FetchAnyVerifiableCredentialError.expiredInvitation))

    #expect(viewModel.error as? InvitationError == .expiredInvitation)
    #expect(viewModel.errorCode != nil)
    #expect(analytics.logErrorEventCallsCount == 1)
  }

  @Test
  func transactionCodeFailedWithErrorDataset_opensErrorPage() async throws {
    let onCompletion = try await openTransactionCodeSheet()

    onCompletion(.failed(OpenID4VCIRepositoryError.invalidRequest("invalid_request")))

    #expect(viewModel.error as? InvitationError == .oAuth(.invalidRequest("invalid_request")))
    switch viewModel.destination {
    case .loadingError:
      break
    default:
      Issue.record("Expected loading error destination")
    }
  }

  @Test(arguments: [InvitationOrigin.scan, .deeplink])
  func transactionCodeCancelled_leavesByOrigin(origin: InvitationOrigin) async {
    let viewModel = InvitationProcessingViewModel(url: Self.url, origin: origin)
    processInvitationUseCase.callAsFunctionUrlReturnValue = .credentialOffer(.Mock.sample(requiredTransactionCode: TransactionCode()))
    await viewModel.onAppear()
    guard case .transactionCode(_, _, let onCompletion) = viewModel.destination else {
      Issue.record("Expected transaction code destination")
      return
    }

    onCompletion(.cancelled)

    #expect(viewModel.isBackToScannerTriggered == (origin == .scan))
    #expect(viewModel.isNavigationCloseTriggered == (origin == .deeplink))
    #expect(!issueCredentialUseCase.callAsFunctionContextTransactionCodeCalled)
  }

  @Test
  func onAppear_presentation_opensPresentation() async {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSample
    processInvitationUseCase.callAsFunctionUrlReturnValue = .presentation(context)

    await viewModel.onAppear()

    #expect(viewModel.error == nil)
    #expect(!viewModel.hasLeft)
    switch viewModel.destination {
    case .external(.presentation(let receivedContext)):
      #expect(receivedContext == context)
    default:
      Issue.record("Expected presentation destination")
    }
  }

  @Test
  func onAppear_bluetoothPermissionRequired_requestsPermission() async {
    processInvitationUseCase.callAsFunctionUrlReturnValue = .bluetoothPermissionRequired

    await viewModel.onAppear()

    #expect(viewModel.bluetoothPermissionStatus == .requestPermission)
    #expect(viewModel.destination == nil)
    #expect(viewModel.error == nil)
    #expect(!viewModel.hasLeft)
    #expect(!processProximityEngagementUseCase.callAsFunctionUrlCalled)
  }

  @Test
  func onAppear_processingThrows_showsError() async {
    processInvitationUseCase.callAsFunctionUrlThrowableError = TestingError.error

    await viewModel.onAppear()

    #expect(viewModel.error as? InvitationError == .invalidQRCode())
    #expect(viewModel.destination == nil)
    #expect(!viewModel.hasLeft)
    #expect(analytics.logErrorEventCallsCount == 1)
  }

  @Test
  func onAppear_wrongScheme_doesNotLogError() async {
    processInvitationUseCase.callAsFunctionUrlThrowableError = ProcessInvitationUseCaseError.wrongScheme

    await viewModel.onAppear()

    #expect(viewModel.error as? InvitationError == .invalidQRCode())
    #expect(viewModel.errorCode == nil)
    #expect(!analytics.logErrorEventCalled)
  }

  @Test
  func onAppear_cancelledProcessing_ignoresResult() async {
    processInvitationUseCase.callAsFunctionUrlClosure = { [viewModel] _ in
      viewModel?.cancelProcessing()
      return .credentialOffer(CredentialIssuanceContext.Mock.sample)
    }

    await viewModel.onAppear()

    #expect(processInvitationUseCase.callAsFunctionUrlCallsCount == 1)
    #expect(viewModel.destination == nil)
    #expect(viewModel.error == nil)
    #expect(!viewModel.hasLeft)
    #expect(!issueCredentialUseCase.callAsFunctionContextTransactionCodeCalled)
  }

  @Test
  func onAppear_afterCompletedRun_doesNotProcessAgain() async {
    processInvitationUseCase.callAsFunctionUrlThrowableError = TestingError.error
    await viewModel.onAppear()
    viewModel.cancelProcessing()

    await viewModel.onAppear()

    #expect(processInvitationUseCase.callAsFunctionUrlCallsCount == 1)
    #expect(viewModel.error as? InvitationError == .invalidQRCode())
  }

  @Test
  func onAppear_afterCancelledRun_processesAgain() async {
    processInvitationUseCase.callAsFunctionUrlClosure = { [viewModel] _ in
      viewModel?.cancelProcessing()
      return .presentation(AuthorizationRequestContext.Mock.vcSdJwtSample)
    }

    await viewModel.onAppear()

    processInvitationUseCase.callAsFunctionUrlClosure = nil
    processInvitationUseCase.callAsFunctionUrlReturnValue = .presentation(AuthorizationRequestContext.Mock.vcSdJwtSample)

    await viewModel.onAppear()

    #expect(processInvitationUseCase.callAsFunctionUrlCallsCount == 2)
    switch viewModel.destination {
    case .external(.presentation):
      break
    default:
      Issue.record("Expected presentation destination")
    }
  }

  @Test
  func onAppear_afterRunCancelledDuringIssuance_processesAgain() async {
    processInvitationUseCase.callAsFunctionUrlReturnValue = .credentialOffer(CredentialIssuanceContext.Mock.sample)
    issueCredentialUseCase.callAsFunctionContextTransactionCodeClosure = { [viewModel] _, _ in
      viewModel?.cancelProcessing()
      return .deferred
    }

    await viewModel.onAppear()

    issueCredentialUseCase.callAsFunctionContextTransactionCodeClosure = nil
    issueCredentialUseCase.callAsFunctionContextTransactionCodeReturnValue = .deferred

    await viewModel.onAppear()

    #expect(processInvitationUseCase.callAsFunctionUrlCallsCount == 2)
    #expect(issueCredentialUseCase.callAsFunctionContextTransactionCodeCallsCount == 2)
    #expect(viewModel.isDeferredCredentialSaved)
  }

  @Test
  func onAppear_errorDataset_opensErrorPage() async throws {
    let response = PresentationResponse(redirectUri: URL(string: "https://verifier.ch"))
    processInvitationUseCase.callAsFunctionUrlThrowableError = FetchAuthorizationRequestUseCaseError.unknownRegistry(presentationResponse: response)

    await viewModel.onAppear()

    #expect(viewModel.error as? InvitationError == .unknownRegistry)
    #expect(analytics.logErrorEventCallsCount == 1)
    switch viewModel.destination {
    case .loadingError(_, _, let receivedResponse):
      let errorCode = try #require(viewModel.errorCode)
      let event = try #require(analytics.logErrorEventReceivedErrorEvent as? AppErrorEvent)
      #expect(errorCode == event.displayCode)
      #expect(errorCode.hasPrefix("IPFR402-"))
      #expect(receivedResponse == response)
    default:
      Issue.record("Expected loading error destination")
    }
  }

  @Test(.timeLimit(.minutes(1)), arguments: [InvitationOrigin.scan, .deeplink])
  func errorPageClose_leavesByOrigin(origin: InvitationOrigin) async {
    let viewModel = InvitationProcessingViewModel(url: Self.url, origin: origin)
    let response = PresentationResponse(redirectUri: URL(string: "https://verifier.ch"))
    processInvitationUseCase.callAsFunctionUrlThrowableError = FetchAuthorizationRequestUseCaseError.unknownRegistry(presentationResponse: response)
    await viewModel.onAppear()
    guard case .loadingError(_, let onClose, _) = viewModel.destination else {
      Issue.record("Expected loading error destination")
      return
    }

    onClose(Void())
    while !viewModel.hasLeft {
      await Task.yield()
    }

    #expect(viewModel.isBackToScannerTriggered == (origin == .scan))
    #expect(viewModel.isNavigationCloseTriggered == (origin == .deeplink))
  }

  @Test(arguments: [InvitationOrigin.scan, .deeplink])
  func close_leavesByOriginAndCancelsProcessing(origin: InvitationOrigin) async {
    let viewModel = InvitationProcessingViewModel(url: Self.url, origin: origin)
    processInvitationUseCase.callAsFunctionUrlClosure = { [viewModel] _ in
      viewModel.close()
      return .presentation(AuthorizationRequestContext.Mock.vcSdJwtSample)
    }

    await viewModel.onAppear()

    #expect(viewModel.isBackToScannerTriggered == (origin == .scan))
    #expect(viewModel.isNavigationCloseTriggered == (origin == .deeplink))
    #expect(viewModel.destination == nil)
  }

  @Test(.timeLimit(.minutes(1)))
  func onAppear_processingOutlastsDelay_announcesProcessingInProgress() async {
    Container.shared.announcementDelay.register { .milliseconds(10) }
    let viewModel = InvitationProcessingViewModel(url: Self.url, origin: .scan)
    processInvitationUseCase.callAsFunctionUrlClosure = { [accessibilityFeedback] _ in
      while accessibilityFeedback?.announceProcessingInProgressCalled == false {
        try await Task.sleep(for: .milliseconds(10))
      }
      return .presentation(AuthorizationRequestContext.Mock.vcSdJwtSample)
    }

    await viewModel.onAppear()

    #expect(accessibilityFeedback.announceProcessingInProgressCallsCount == 1)
  }

  @Test
  func onAppear_processingFinishesBeforeDelay_doesNotAnnounceProcessingInProgress() async {
    processInvitationUseCase.callAsFunctionUrlReturnValue = .presentation(AuthorizationRequestContext.Mock.vcSdJwtSample)

    await viewModel.onAppear()

    #expect(!accessibilityFeedback.announceProcessingInProgressCalled)
  }

  @Test
  func close_whileProcessingContinues_doesNotAnnounceProcessingInProgress() async {
    Container.shared.announcementDelay.register { .milliseconds(10) }
    let viewModel = InvitationProcessingViewModel(url: Self.url, origin: .scan)
    processInvitationUseCase.callAsFunctionUrlClosure = { [viewModel] _ in
      viewModel.close()
      await withCheckedContinuation { continuation in
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { continuation.resume() }
      }
      return .presentation(AuthorizationRequestContext.Mock.vcSdJwtSample)
    }

    await viewModel.onAppear()

    #expect(!accessibilityFeedback.announceProcessingInProgressCalled)
  }

  @Test(arguments: [BluetoothPermissionStatus.requestPermission, .goToSettings])
  func onBluetoothPermissionChange_notAuthorized_noProcess(_ permission: BluetoothPermissionStatus) async {
    processInvitationUseCase.callAsFunctionUrlReturnValue = .bluetoothPermissionRequired
    await viewModel.onAppear()

    await viewModel.onBluetoothPermissionChange(permission)

    #expect(viewModel.bluetoothPermissionStatus == permission)
    #expect(viewModel.destination == nil)
    #expect(!viewModel.hasLeft)
    #expect(!processProximityEngagementUseCase.callAsFunctionUrlCalled)
  }

  @Test
  func onBluetoothPermissionChange_authorized_opensPresentation() async {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSampleProximity
    let viewModel = InvitationProcessingViewModel(url: Self.proximityURL, origin: .scan)
    processInvitationUseCase.callAsFunctionUrlReturnValue = .bluetoothPermissionRequired
    processProximityEngagementUseCase.callAsFunctionUrlReturnValue = .presentation(context)
    await viewModel.onAppear()

    await viewModel.onBluetoothPermissionChange(.authorized)

    #expect(viewModel.bluetoothPermissionStatus == .authorized)
    #expect(processInvitationUseCase.callAsFunctionUrlCallsCount == 1)
    #expect(processProximityEngagementUseCase.callAsFunctionUrlCallsCount == 1)
    #expect(processProximityEngagementUseCase.callAsFunctionUrlReceivedUrl == Self.proximityURL)
    switch viewModel.destination {
    case .external(.presentation(let receivedContext)):
      #expect(receivedContext == context)
    default:
      Issue.record("Expected presentation destination")
    }
  }

  @Test
  func onBluetoothPermissionChange_processingThrows_error() async {
    let viewModel = InvitationProcessingViewModel(url: Self.proximityURL, origin: .scan)
    processInvitationUseCase.callAsFunctionUrlReturnValue = .bluetoothPermissionRequired
    processProximityEngagementUseCase.callAsFunctionUrlThrowableError = ProcessProximityEngagementUseCaseError.missingAuthorizationRequest
    await viewModel.onAppear()

    await viewModel.onBluetoothPermissionChange(.authorized)

    #expect(viewModel.error as? InvitationError == .invalidQRCode())
    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(viewModel.errorCode == (analytics.logErrorEventReceivedErrorEvent as? AppErrorEvent)?.displayCode)
    #expect(viewModel.errorCode?.hasPrefix("IPPP400-") == true)
  }

  @Test
  func onBluetoothPermissionChange_cancelledProcessing_ignoresResult() async {
    processInvitationUseCase.callAsFunctionUrlReturnValue = .bluetoothPermissionRequired
    processProximityEngagementUseCase.callAsFunctionUrlClosure = { [viewModel] _ in
      viewModel?.cancelProcessing()
      return .presentation(AuthorizationRequestContext.Mock.vcSdJwtSampleProximity)
    }
    await viewModel.onAppear()

    await viewModel.onBluetoothPermissionChange(.authorized)

    #expect(processProximityEngagementUseCase.callAsFunctionUrlCallsCount == 1)
    #expect(viewModel.destination == nil)
    #expect(viewModel.error == nil)
    #expect(!viewModel.hasLeft)
  }

  // MARK: Private

  private static let url = URL(string: "openid-credential-offer://url")!
  private static let proximityURL = URL(string: "mdoc://url")!

  private var processInvitationUseCase: ProcessInvitationUseCaseProtocolSpy!
  private var processProximityEngagementUseCase: ProcessProximityEngagementUseCaseProtocolSpy!
  private var issueCredentialUseCase: IssueCredentialUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!
  private var accessibilityFeedback: InvitationAccessibilityFeedbackProtocolSpy!
  private var viewModel: InvitationProcessingViewModel!

  private func openTransactionCodeSheet() async throws -> Callback<TransactionCodeResult> {
    processInvitationUseCase.callAsFunctionUrlReturnValue = .credentialOffer(.Mock.sample(requiredTransactionCode: TransactionCode()))
    await viewModel.onAppear()
    guard case .transactionCode(_, _, let onCompletion) = viewModel.destination else {
      throw TestingError.error
    }
    return onCompletion
  }

  private mutating func registerMocks() {
    let processInvitationUseCase = ProcessInvitationUseCaseProtocolSpy()
    self.processInvitationUseCase = processInvitationUseCase
    Container.shared.processInvitationUseCase.register { processInvitationUseCase }

    let processProximityEngagementUseCase = ProcessProximityEngagementUseCaseProtocolSpy()
    self.processProximityEngagementUseCase = processProximityEngagementUseCase
    Container.shared.processProximityEngagementUseCase.register { processProximityEngagementUseCase }

    let issueCredentialUseCase = IssueCredentialUseCaseProtocolSpy()
    self.issueCredentialUseCase = issueCredentialUseCase
    Container.shared.issueCredentialUseCase.register { issueCredentialUseCase }

    let analytics = AnalyticsProtocolSpy()
    self.analytics = analytics
    Container.shared.analytics.register { analytics }

    let accessibilityFeedback = InvitationAccessibilityFeedbackProtocolSpy()
    self.accessibilityFeedback = accessibilityFeedback
    Container.shared.accessibilityFeedback.register { accessibilityFeedback }
  }

}

// MARK: - InvitationProcessingViewModel + Navigation

extension InvitationProcessingViewModel {
  fileprivate var hasLeft: Bool {
    isBackToScannerTriggered || isNavigationCloseTriggered || isDeferredCredentialSaved
  }
}
