import BITAppAuth
import BITCore
import FactoryKit
import Foundation
import NavigatorUI
import Spyable
import XCTest
@testable import BITAppAttestation
@testable import BITAVWrapper
@testable import BITEIDRequest
@testable import BITL10n
@testable import BITLocalAuthentication
@testable import BITTestingCore
@testable import BITTheming

// swiftlint:disable implicitly_unwrapped_optional force_unwrapping force_cast

@MainActor
final class SetupViewModelTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()
    let userSession = SessionSpy()
    self.userSession = userSession
    let validateDeviceSecurityRequirementsUseCase = ValidateDeviceSecurityRequirementsUseCaseProtocolSpy()
    self.validateDeviceSecurityRequirementsUseCase = validateDeviceSecurityRequirementsUseCase
    mockContext = LAContextProtocolSpy()
    eidRequestContext = EIDRequestContext()
    let eidRequestContext = eidRequestContext
    Container.shared.eidRequestContext.register { eidRequestContext! }

    let avBeam = AVBeamProtocolSpy()
    self.avBeam = avBeam
    let appId = appId
    Container.shared.avBeam.register { avBeam }
    Container.shared.avBeamAppID.register { appId }

    Container.shared.userSession.register { userSession }
    Container.shared.validateDeviceSecurityRequirementsUseCase.register { validateDeviceSecurityRequirementsUseCase }

    success()
  }

  override func tearDown() async throws {
    Container.shared.reset()
    try await super.tearDown()
  }

  func testFetchAttestations_noContext_returnsEarly() async {
    userSession.context = nil

    await viewModel.fetchAttestations()

    XCTAssertFalse(validateDeviceSecurityRequirementsUseCase.callAsFunctionCalled)

    XCTAssertEqual(viewModel.destination, .error(.retry(AppErrorEvent(from: UserSessionError.notLoggedIn), { _ in })))
  }

  func testFetchAttestations_withContext_success() async {
    await viewModel.fetchAttestations()
    viewModel.didReceiveNotification(notification: .initialized)

    XCTAssertTrue(validateDeviceSecurityRequirementsUseCase.callAsFunctionCalled)
    XCTAssertEqual(avBeam.shutdownCallsCount, 1)
    XCTAssertEqual(viewModel.destination, .legalRepresentant)
    XCTAssertTrue(eidRequestContext.isSDKInitialized)
  }

  func testFetchAttestations_clientAttestationFails_displaysErrorView() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionThrowableError = ValidateDeviceSecurityRequirementsUseCaseError.invalidClientAttestation

    await viewModel.fetchAttestations()

    XCTAssertEqual(viewModel.destination, .error(.clientAttestation(AppErrorEvent(from: ValidateDeviceSecurityRequirementsUseCaseError.invalidClientAttestation))))
  }

  func testFetchAttestations_keyAttestationFails_displaysErrorView() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionThrowableError = ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation

    await viewModel.fetchAttestations()

    XCTAssertEqual(viewModel.destination, .error(.keyAttestation(AppErrorEvent(from: ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation))))
  }

  func testFetchAttestations_attestationTimeout_displaysErrorView() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionThrowableError =
      ValidateDeviceSecurityRequirementsUseCaseError.attestationTimeout

    await viewModel.fetchAttestations()

    XCTAssertEqual(viewModel.destination, .error(.attestationService(AppErrorEvent(from: ValidateDeviceSecurityRequirementsUseCaseError.attestationTimeout))))
  }

  func testFetchAttestations_attestationServiceDeactivated_displaysErrorView() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionThrowableError =
      ValidateDeviceSecurityRequirementsUseCaseError.attestationServiceDeactivated

    await viewModel.fetchAttestations()

    XCTAssertEqual(viewModel.destination, .error(.attestationService(AppErrorEvent(from: ValidateDeviceSecurityRequirementsUseCaseError.attestationServiceDeactivated))))
  }

  func testFetchAttestations_sdkInitializationFails_displaysRetryErrorAndDoesNotNavigate() async {
    avBeam.initializeUsingThrowableError = TestingError.error

    await viewModel.fetchAttestations()
    viewModel.didReceiveError(error: .moduleNotInitialized)
    viewModel.didReceiveNotification(notification: .initialized)

    if case .error = viewModel.destination {
      XCTAssertTrue(true)
    } else {
      XCTFail("viewModel.destination should be .error")
    }
    XCTAssertFalse(eidRequestContext.isSDKInitialized)
  }

  func testFetchAttestations_attestationFailsThenSDKInitialized_keepsErrorDestination() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionThrowableError = ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation

    await viewModel.fetchAttestations()
    viewModel.didReceiveNotification(notification: .initialized)

    XCTAssertEqual(viewModel.destination, .error(.keyAttestation(AppErrorEvent(from: ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation))))
    XCTAssertFalse(eidRequestContext.isSDKInitialized)
  }

  func testFetchAttestations_retryAfterFailure_clearsStoredError() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionThrowableError = ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation
    await viewModel.fetchAttestations()
    validateDeviceSecurityRequirementsUseCase.callAsFunctionThrowableError = nil
    viewModel.destination = nil

    await viewModel.fetchAttestations()
    viewModel.didReceiveNotification(notification: .initialized)

    XCTAssertEqual(viewModel.destination, .legalRepresentant)
  }

  func testFetchAttestations_registersDelegate() async {
    XCTAssertNil(avBeam.messageDelegate)

    await viewModel.fetchAttestations()

    XCTAssertTrue(avBeam.messageDelegate === viewModel)
  }

  func testFetchAttestations_afterOnDisappear_registersDelegateAgain() async {
    await viewModel.fetchAttestations()
    viewModel.onDisappear()

    await viewModel.fetchAttestations()

    XCTAssertTrue(avBeam.messageDelegate === viewModel)
  }

  func testOnDisappear_removesDelegate() async {
    await viewModel.fetchAttestations()

    viewModel.onDisappear()

    XCTAssertNil(avBeam.messageDelegate)
  }

  func testCancelInitialization_sdkIsStopped() {
    viewModel.cancelInitialization(Navigator(configuration: NavigationConfiguration()))

    XCTAssertEqual(avBeam.shutdownCallsCount, 1)
  }

  // MARK: Private

  private var viewModel: SetupViewModel!
  private var userSession: SessionSpy!
  private var validateDeviceSecurityRequirementsUseCase: ValidateDeviceSecurityRequirementsUseCaseProtocolSpy!
  private var mockContext: LAContextProtocolSpy!
  private var avBeam: AVBeamProtocolSpy!
  private var eidRequestContext: EIDRequestContext!
  private let appId = "test-app-id"

  private func success() {
    userSession.context = mockContext
    viewModel = SetupViewModel()
  }
}

// swiftlint:enable implicitly_unwrapped_optional force_unwrapping force_cast
