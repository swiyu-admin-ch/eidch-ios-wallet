// swiftlint:disable force_unwrapping implicitly_unwrapped_optional
import BITL10n
import FactoryKit
import XCTest
@testable import BITAppAuth
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITNetworking
@testable import BITNonCompliance
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore
@testable import BITTheming

// MARK: - PresentationRequestReviewViewModelTests

@MainActor
class PresentationRequestReviewViewModelTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()
    Container.shared.reset()
    registerMocks()

    context = makeContext()
    viewModel = await makeAuthorizedViewModel(context: context)
  }

  override func tearDown() async throws {
    Container.shared.reset()
    try await super.tearDown()
  }

  func testInit_loadingWithoutAlert() {
    viewModel = PresentationRequestReviewViewModel(context: context)

    XCTAssertEqual(viewModel.state, .loading)
    XCTAssertNil(viewModel.alert)
  }

  func testInit_singleCompatibleCredential_hidesBackButton() {
    viewModel = PresentationRequestReviewViewModel(context: context)

    XCTAssertEqual(context.compatibleCredentials.count, 1)
    XCTAssertTrue(viewModel.isBackButtonHidden)
  }

  func testInit_multipleCompatibleCredentials_showsBackButton() {
    let multiContext = AuthorizationRequestContext(
      authorizationRequestJWS: AuthorizationRequestJWS.Mock.sample,
      compatibleCredentials: CompatibleCredential.Mock.array)
    multiContext.selectedCredential = CompatibleCredential.Mock.BIT

    viewModel = PresentationRequestReviewViewModel(context: multiContext)

    XCTAssertGreaterThan(multiContext.compatibleCredentials.count, 1)
    XCTAssertFalse(viewModel.isBackButtonHidden)
  }

  @MainActor
  func testUpdateCredential_beforeProtectedClaimsCheckPasses_showsResultOnceAuthorized() async {
    viewModel = PresentationRequestReviewViewModel(context: context)

    viewModel.updateCredential(with: colorSchemeMock)

    XCTAssertEqual(viewModel.state, .loading)

    await viewModel.send(.onAppear)

    guard case .result(let viewState) = viewModel.state else {
      return XCTFail("Wrong state: \(viewModel.state)")
    }
    XCTAssertEqual(viewState.credential.colorScheme, colorSchemeMock)
  }

  @MainActor
  func testUpdateCredential_afterProtectedClaimsCheckPassed_showsResult() async {
    viewModel = PresentationRequestReviewViewModel(context: context)
    await viewModel.send(.onAppear)

    viewModel.updateCredential(with: colorSchemeMock)

    guard case .result(let viewState) = viewModel.state else {
      return XCTFail("Wrong state: \(viewModel.state)")
    }
    XCTAssertEqual(viewState.credential.colorScheme, colorSchemeMock)
  }

  func testUpdateCredential_result_updatesCredential() {
    if case .result(let oldViewState) = viewModel.state {
      let colorScheme = "other"
      viewModel.updateCredential(with: colorScheme)

      if case .result(let viewState) = viewModel.state {
        XCTAssertEqual(viewState.credential.credential, oldViewState.credential.credential)
        XCTAssertEqual(viewState.credential.colorScheme, colorScheme)
        XCTAssertEqual(viewState.verifierDisplay, oldViewState.verifierDisplay)
        XCTAssertEqual(viewState.claimBadges, oldViewState.claimBadges)
        XCTAssertEqual(viewState.clusters, oldViewState.clusters)
        return
      }
    }
    XCTFail("Wrong state: \(viewModel.state)")
  }

  func testUpdateCredential_processing_updatesCredential() async {
    if case .result(let resultViewState) = viewModel.state {
      await viewModel.send(.submit(resultViewState, true))
      if case .processing(let oldViewState) = viewModel.state {
        let colorScheme = "other"

        viewModel.updateCredential(with: colorScheme)

        if case .processing(let viewState) = viewModel.state {
          XCTAssertEqual(viewState.credential.credential, oldViewState.credential.credential)
          XCTAssertEqual(viewState.credential.colorScheme, colorScheme)
          XCTAssertEqual(viewState.verifierDisplay, oldViewState.verifierDisplay)
          XCTAssertEqual(viewState.isMessagePresented, oldViewState.isMessagePresented)
          return
        }
      }
    }
    XCTFail("Wrong state: \(viewModel.state)")
  }

  func testOnAppear_pvaTSValid_justRuns() async {
    await viewModel.send(.onAppear)

    XCTAssertNil(viewModel.destination)
  }

  func testOnAppear_withoutProtectedClaims_showsResultAndCallsValidatorOnce() async {
    registerMocks()
    viewModel = PresentationRequestReviewViewModel(context: context)
    viewModel.updateCredential(with: colorSchemeMock)

    await viewModel.send(.onAppear)

    guard case .result = viewModel.state else {
      return XCTFail("Wrong state: \(viewModel.state)")
    }
    XCTAssertEqual(validateVerificationAuthorizationTrustStatementUseCase.callAsFunctionAuthorizationRequestRequestedClaimsCallsCount, 1)
  }

  func testOnAppear_unauthorizedVerification_navigatesToGovernanceErrorWithoutShowingConsent() async {
    validateVerificationAuthorizationTrustStatementUseCase.callAsFunctionAuthorizationRequestRequestedClaimsThrowableError =
      ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification
    viewModel = PresentationRequestReviewViewModel(context: context)

    await viewModel.send(.onAppear)

    XCTAssertEqual(viewModel.state, .loading)
    viewModel.updateCredential(with: colorSchemeMock)
    XCTAssertEqual(viewModel.state, .loading)

    guard case .error(let dataset, let destinationContext) = viewModel.destination else {
      return XCTFail("Expected error destination")
    }
    XCTAssertEqual(destinationContext, context)
    XCTAssertEqual(
      dataset,
      ErrorDataset.governanceError(
        rawErrorCode: GovernanceError.unauthorizedVerification.rawValue,
        errorDescription: L10n.tkPresentErrorUnauthorizedVerificationSecondary))
    XCTAssertEqual(dataset.error as? ValidateVerificationAuthorizationTrustStatementUseCaseError, .unauthorizedVerification)
  }

  func testOnAppear_unauthorizedVerification_hidesBackButtonWithSeveralCompatibleCredentials() async {
    let multiContext = AuthorizationRequestContext(
      authorizationRequestJWS: AuthorizationRequestJWS.Mock.sample,
      compatibleCredentials: CompatibleCredential.Mock.array)
    multiContext.selectedCredential = CompatibleCredential.Mock.BIT
    validateVerificationAuthorizationTrustStatementUseCase.callAsFunctionAuthorizationRequestRequestedClaimsThrowableError =
      ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification
    viewModel = PresentationRequestReviewViewModel(context: multiContext)
    XCTAssertFalse(viewModel.isBackButtonHidden)

    await viewModel.send(.onAppear)

    XCTAssertTrue(viewModel.isBackButtonHidden)
  }

  func testOnAppear_pvaTSValidatorThrowsError_keepsConsentHidden() async {
    validateVerificationAuthorizationTrustStatementUseCase.callAsFunctionAuthorizationRequestRequestedClaimsThrowableError = TestingError.error
    viewModel = PresentationRequestReviewViewModel(context: context)

    await viewModel.send(.onAppear)
    viewModel.updateCredential(with: colorSchemeMock)

    XCTAssertEqual(viewModel.state, .loading)

    guard case .error(let dataset, let destinationContext) = viewModel.destination else {
      return XCTFail("Expected error destination")
    }
    XCTAssertEqual(destinationContext, context)
    XCTAssertEqual(
      dataset,
      ErrorDataset.governanceError(
        rawErrorCode: GovernanceError.unauthorizedVerification.rawValue,
        errorDescription: L10n.tkPresentErrorUnauthorizedVerificationSecondary))
    XCTAssertEqual(dataset.error as? TestingError, .error)
  }

  func testSubmit_Success_stateIsProcessingAndNavigatesToDataTransmitted() async {
    if case .result(let oldViewState) = viewModel.state {

      await viewModel.send(.submit(oldViewState, false))

      if case .processing(let viewState) = viewModel.state {
        XCTAssertEqual(viewState.credential, oldViewState.credential)
        XCTAssertEqual(viewState.verifierDisplay, oldViewState.verifierDisplay)
        XCTAssertEqual(viewState.isMessagePresented, false)
        switch viewModel.destination {
        case .result(let state, let destinationContext):
          XCTAssertEqual(state, .dataTransmitted(nil))
          XCTAssertEqual(destinationContext, context)
        default:
          XCTFail("Expected result state destination")
        }
        return
      }
    }
    XCTFail("Wrong state: \(viewModel.state)")
  }

  func testSubmit_Success_passesArguments() async {
    if case .result(let oldViewState) = viewModel.state {

      await viewModel.send(.submit(oldViewState, false))

      if case .processing = viewModel.state {
        XCTAssertEqual(submitPresentationUseCase.executeContextCallsCount, 1)
        XCTAssertEqual(submitPresentationUseCase.executeContextReceivedContext?.authorizationRequest, context.authorizationRequest)
        XCTAssertFalse(declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityCalled)
        return
      }
    }
    XCTFail("Wrong state: \(viewModel.state)")
  }

  func testSubmit_redirect_navigatesToDataTransmitted() async {
    let presentationResponse = PresentationResponse(redirectUri: redirectUri)
    submitPresentationUseCase.executeContextReturnValue = .just(.success(presentationResponse))
    guard case .result(let oldViewState) = viewModel.state else {
      return XCTFail("Wrong state: \(viewModel.state)")
    }

    await viewModel.send(.submit(oldViewState, false))

    guard case .result(let state, let destinationContext) = viewModel.destination else {
      return XCTFail("Expected result state destination")
    }
    XCTAssertEqual(state, .dataTransmitted(presentationResponse))
    XCTAssertEqual(destinationContext, context)
  }

  func testSubmit_progressEvent_updatesProcessingProgress() async {
    if case .result(let oldViewState) = viewModel.state {
      let progress = 0.42
      submitPresentationUseCase.executeContextReturnValue = .just(.progress(0.42), .success(nil))

      await viewModel.send(.submit(oldViewState, false))

      if case .processing(let viewState) = viewModel.state {
        XCTAssertEqual(viewState.progress, progress)
        switch viewModel.destination {
        case .result(let state, let destinationContext):
          XCTAssertEqual(state, .dataTransmitted(nil))
          XCTAssertEqual(destinationContext, context)
        default:
          XCTFail("Expected result state destination")
        }
        return
      }
    }
    XCTFail("Wrong state: \(viewModel.state)")
  }

  func testSubmit_businessExpiredCredential_showsAlert() async {
    await presentWithPresentableItem(status: .businessExpired)

    if case .result(let oldViewState) = viewModel.state {
      await viewModel.send(.submit(oldViewState, false))

      if case .result = viewModel.state {
        XCTAssertEqual(viewModel.alert, .businessExpiredCredential)
        XCTAssertNil(viewModel.destination)
        XCTAssertFalse(submitPresentationUseCase.executeContextCalled)
        return
      }
    }

    XCTFail("Wrong state: \(viewModel.state)")
  }

  func testSubmit_nonCompliantActor_showsAlert() async {
    context = makeContext(actorCompliance: .notCompliant(nil))
    viewModel = await makeAuthorizedViewModel(context: context)

    if case .result(let oldViewState) = viewModel.state {
      await viewModel.send(.submit(oldViewState, false))

      if case .result = viewModel.state {
        XCTAssertEqual(viewModel.alert, .nonCompliantActor)
        XCTAssertNil(viewModel.destination)
        XCTAssertFalse(submitPresentationUseCase.executeContextCalled)
        return
      }
    }

    XCTFail("Wrong state: \(viewModel.state)")
  }

  func testSubmit_nonCompliantActorWithForce_submits() async {
    context = makeContext(actorCompliance: .notCompliant(nil))
    viewModel = await makeAuthorizedViewModel(context: context)

    if case .result(let oldViewState) = viewModel.state {
      await viewModel.send(.submit(oldViewState, true))

      if case .processing = viewModel.state {
        XCTAssertNil(viewModel.alert)
        XCTAssertTrue(submitPresentationUseCase.executeContextCalled)
        return
      }
    }

    XCTFail("Wrong state: \(viewModel.state)")
  }

  func testSubmit_businessExpiredCredentialWithForce_submits() async {
    await presentWithPresentableItem(status: .businessExpired)

    if case .result(let oldViewState) = viewModel.state {
      await viewModel.send(.submit(oldViewState, true))

      if case .processing = viewModel.state {
        XCTAssertNil(viewModel.alert)
        XCTAssertTrue(submitPresentationUseCase.executeContextCalled)
        return
      }
    }

    XCTFail("Wrong state: \(viewModel.state)")
  }

  func testSubmit_unregisteredRequest_showsAlert() async {
    context = makeContext(hasVerifiedQuery: false)
    viewModel = await makeAuthorizedViewModel(context: context)

    if case .result(let oldViewState) = viewModel.state {
      await viewModel.send(.submit(oldViewState, false))

      if case .result = viewModel.state {
        XCTAssertEqual(viewModel.alert, .unregisteredRequest)
        XCTAssertNil(viewModel.destination)
        XCTAssertFalse(submitPresentationUseCase.executeContextCalled)
        return
      }
    }

    XCTFail("Wrong state: \(viewModel.state)")
  }

  func testSubmit_suspendedCredential_showsAlert() async {
    await presentWithPresentableItem(status: .suspended)

    if case .result(let oldViewState) = viewModel.state {
      await viewModel.send(.submit(oldViewState, false))

      if case .result = viewModel.state {
        XCTAssertEqual(viewModel.alert, .suspendedCredential)
        XCTAssertNil(viewModel.destination)
        XCTAssertFalse(submitPresentationUseCase.executeContextCalled)
        return
      }
    }

    XCTFail("Wrong state: \(viewModel.state)")
  }

  func testSubmit_useCaseThrowsNetworkError_navigatesToDataTransmitted() async {
    if case .result(let oldViewState) = viewModel.state {
      submitPresentationUseCase.executeContextReturnValue = .fail(NetworkError(status: .badRequest))

      await viewModel.send(.submit(oldViewState, false))

      switch viewModel.destination {
      case .result(let state, let destinationContext):
        XCTAssertEqual(state, .dataTransmitted(nil))
        XCTAssertEqual(destinationContext, context)
      default:
        XCTFail("Expected result state destination")
      }
    } else {
      XCTFail("Wrong state: \(viewModel.state)")
    }
  }

  func testSubmit_useCaseThrowsHostnameNotFound_navigatesToError() async {
    guard case .result(let oldViewState) = viewModel.state else {
      XCTFail("Wrong state: \(viewModel.state)")
      return
    }

    submitPresentationUseCase.executeContextReturnValue = .fail(NetworkError(status: .hostnameNotFound))

    await viewModel.send(.submit(oldViewState, false))

    switch viewModel.destination {
    case .result(let state, let destinationContext):
      guard case .error(let errorEvent) = state else {
        return XCTFail("Expected error result state")
      }
      XCTAssertEqual((errorEvent.error() as? NetworkError)?.status, .hostnameNotFound)
      XCTAssertEqual(destinationContext, context)
    default:
      XCTFail("Expected result state destination")
    }
  }

  func testSubmit_useCaseThrowsTimeout_navigatesToError() async {
    guard case .result(let oldViewState) = viewModel.state else {
      XCTFail("Wrong state: \(viewModel.state)")
      return
    }

    submitPresentationUseCase.executeContextReturnValue = .fail(NetworkError(status: .timeout))

    await viewModel.send(.submit(oldViewState, false))

    switch viewModel.destination {
    case .result(let state, let destinationContext):
      guard case .error(let errorEvent) = state else {
        return XCTFail("Expected error result state")
      }
      XCTAssertEqual((errorEvent.error() as? NetworkError)?.status, .timeout)
      XCTAssertEqual(destinationContext, context)
    default:
      XCTFail("Expected result state destination")
    }
  }

  func testSubmitPresentation_useCaseThrowsUserNotLoggedIn_navigatesToError() async {
    guard case .result(let oldViewState) = viewModel.state else {
      return XCTFail("Wrong state: \(viewModel.state)")
    }
    submitPresentationUseCase.executeContextReturnValue = .fail(UserSessionError.notLoggedIn)

    await viewModel.send(.submit(oldViewState, false))

    guard case .result(let viewState) = viewModel.state else {
      return XCTFail("Wrong state: \(viewModel.state)")
    }
    XCTAssertEqual(viewState, oldViewState)
    XCTAssertNil(viewModel.alert)
    XCTAssertFalse(declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityCalled)

    guard case .result(let state, let destinationContext) = viewModel.destination else {
      return XCTFail("Expected error result state")
    }
    guard case .error(let errorEvent) = state else {
      return XCTFail("Expected error result state")
    }
    XCTAssertEqual(errorEvent.error() as? UserSessionError, .notLoggedIn)
    XCTAssertEqual(destinationContext, context)
  }

  func testDeny_success_navigatesToDeny() async throws {
    await viewModel.send(.deny)
    try await viewModel.denyTask?.value

    switch viewModel.destination {
    case .result(let state, let destinationContext):
      XCTAssertEqual(state, .deny(nil))
      XCTAssertEqual(destinationContext, context)
    default:
      XCTFail("Expected result state destination")
    }
    XCTAssertEqual(declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityCallsCount, 1)
    XCTAssertEqual(declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityReceivedArguments?.context.authorizationRequest, context.authorizationRequest)
    XCTAssertEqual(declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityReceivedArguments?.recordDeclinedActivity, true)
    XCTAssertFalse(submitPresentationUseCase.executeContextCalled)
  }

  func testDeny_declinesTheItemShownOnConsent() async throws {
    await viewModel.send(.deny)
    try await viewModel.denyTask?.value

    let declinedItem = declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityReceivedArguments?.context.selectedCredential?.presentedItem
    XCTAssertNotNil(declinedItem)
    XCTAssertEqual(declinedItem, context.selectedCredential?.presentedItem)
  }

  func testDeny_responseWithRedirect_navigatesToDeny() async {
    let presentationResponse = PresentationResponse(redirectUri: redirectUri)
    declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityReturnValue = presentationResponse

    await viewModel.send(.deny)

    guard case .result(let state, let destinationContext) = viewModel.destination else {
      return XCTFail("Expected result state destination")
    }
    XCTAssertEqual(state, .deny(presentationResponse))
    XCTAssertEqual(destinationContext, context)
  }

  func testDeny_invalidRedirect_navigatesToRedirectErrorView() async {
    declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityThrowableError = PresentationResponseValidationError.invalidRedirectUri

    await viewModel.send(.deny)

    guard case .error(let dataset, nil) = viewModel.destination else {
      return XCTFail("Expected error destination")
    }
    XCTAssertEqual(dataset.error as? PresentationResponseValidationError, .invalidRedirectUri)
  }

  func testDeny_useCaseThrowsError_navigatesToDeny() async throws {
    declinePresentationUseCase.callAsFunctionContextRecordDeclinedActivityThrowableError = TestingError.error

    await viewModel.send(.deny)
    try await viewModel.denyTask?.value

    switch viewModel.destination {
    case .result(let state, let destinationContext):
      XCTAssertEqual(state, .deny(nil))
      XCTAssertEqual(destinationContext, context)
    default:
      XCTFail("Expected result state destination")
    }
  }

  // MARK: Private

  private let colorSchemeMock = "colorScheme"
  private let redirectUri = URL(string: "https://verifier.ch")!

  private var viewModel: PresentationRequestReviewViewModel!
  private var context: AuthorizationRequestContext!
  private var submitPresentationUseCase: SubmitPresentationUseCaseProtocolSpy!
  private var declinePresentationUseCase: DeclinePresentationUseCaseProtocolSpy!
  private var validateVerificationAuthorizationTrustStatementUseCase: ValidateVerificationAuthorizationTrustStatementUseCaseProtocolSpy!

  private func makeAuthorizedViewModel(context: AuthorizationRequestContext) async -> PresentationRequestReviewViewModel {
    let viewModel = PresentationRequestReviewViewModel(context: context)
    await viewModel.send(.onAppear)
    viewModel.updateCredential(with: colorSchemeMock)
    return viewModel
  }

  private func makeContext(
    hasVerifiedQuery: Bool = true,
    actorCompliance: ActorCompliance = .compliant,
    compatibleCredential: CompatibleCredential = .Mock.BIT)
    -> AuthorizationRequestContext
  {
    let jws = hasVerifiedQuery ? AuthorizationRequestJWS.Mock.sample : AuthorizationRequestJWS.Mock.identityTrustedWithoutVerifiedQuery
    return AuthorizationRequestContext(
      authorizationRequestJWS: jws,
      compatibleCredentials: [compatibleCredential],
      actorCompliance: actorCompliance)
  }

  private func presentWithPresentableItem(status: CredentialStatus) async {
    var credential = CompatibleCredential.Mock.BIT.credential
    let index = credential.bundleItems.firstIndex { $0.id == credential.nextPresentableBundleItemId }!
    credential.bundleItems[index].status = status
    context = makeContext(compatibleCredential: CompatibleCredential(
      credential: credential,
      requestedPaths: CompatibleCredential.Mock.BIT.requestedPaths,
      presentingPaths: CompatibleCredential.Mock.BIT.presentingPaths,
      dcqlQueryId: CompatibleCredential.Mock.BIT.dcqlQueryId))
    viewModel = await makeAuthorizedViewModel(context: context)
  }

  private func registerMocks() {
    let submitPresentationUseCase = SubmitPresentationUseCaseProtocolSpy()
    self.submitPresentationUseCase = submitPresentationUseCase
    let declinePresentationUseCase = DeclinePresentationUseCaseProtocolSpy()
    self.declinePresentationUseCase = declinePresentationUseCase
    let validateVerificationAuthorizationTrustStatementUseCase = ValidateVerificationAuthorizationTrustStatementUseCaseProtocolSpy()
    self.validateVerificationAuthorizationTrustStatementUseCase = validateVerificationAuthorizationTrustStatementUseCase
    Container.shared.submitPresentationUseCase.register { submitPresentationUseCase }
    Container.shared.declinePresentationUseCase.register { declinePresentationUseCase }
    Container.shared.validateVerificationAuthorizationTrustStatementUseCase.register { validateVerificationAuthorizationTrustStatementUseCase }

    submitPresentationUseCase.executeContextReturnValue = .just(.success(nil))
  }
}
