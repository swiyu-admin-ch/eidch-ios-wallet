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

    let avBeam = AVBeamProtocolSpy()
    self.avBeam = avBeam
    avBeam.state = .initialized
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
    let startTime = Date()

    await viewModel.fetchAttestations()

    let elapsedTime = Date().timeIntervalSince(startTime)

    XCTAssertTrue(validateDeviceSecurityRequirementsUseCase.callAsFunctionCalled)
    XCTAssertEqual(viewModel.destination, .legalRepresentant)
    XCTAssertGreaterThanOrEqual(elapsedTime, 2.0)
    XCTAssertEqual(avBeam.initializeUsingCallsCount, 1)
    XCTAssertEqual(avBeam.initializeUsingReceivedConfig?.appId, appId)
  }

  func testFetchAttestations_clientAttestationFails_continuesFlow() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionThrowableError = ValidateDeviceSecurityRequirementsUseCaseError.invalidClientAttestation
    let startTime = Date()

    await viewModel.fetchAttestations()

    let elapsedTime = Date().timeIntervalSince(startTime)

    XCTAssertEqual(viewModel.destination, .error(.clientAttestation(AppErrorEvent(from: ValidateDeviceSecurityRequirementsUseCaseError.invalidClientAttestation))))
    XCTAssertGreaterThanOrEqual(elapsedTime, 2.0)
  }

  func testFetchAttestations_keyAttestationFails_continuesFlow() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionThrowableError = ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation
    let startTime = Date()

    await viewModel.fetchAttestations()

    let elapsedTime = Date().timeIntervalSince(startTime)

    XCTAssertEqual(viewModel.destination, .error(.keyAttestation(AppErrorEvent(from: ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation))))
    XCTAssertGreaterThanOrEqual(elapsedTime, 2.0)
  }

  func testFetchAttestations_attestationTimeout_displaysErrorView() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionThrowableError =
      ValidateDeviceSecurityRequirementsUseCaseError.attestationTimeout
    let startTime = Date()

    await viewModel.fetchAttestations()

    let elapsedTime = Date().timeIntervalSince(startTime)

    XCTAssertEqual(viewModel.destination, .error(.attestationService(AppErrorEvent(from: ValidateDeviceSecurityRequirementsUseCaseError.attestationTimeout))))
    XCTAssertGreaterThanOrEqual(elapsedTime, 2.0)
  }

  func testFetchAttestations_attestationServiceDeactivated_displaysErrorView() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionThrowableError =
      ValidateDeviceSecurityRequirementsUseCaseError.attestationServiceDeactivated
    let startTime = Date()

    await viewModel.fetchAttestations()

    let elapsedTime = Date().timeIntervalSince(startTime)

    XCTAssertEqual(viewModel.destination, .error(.attestationService(AppErrorEvent(from: ValidateDeviceSecurityRequirementsUseCaseError.attestationServiceDeactivated))))
    XCTAssertGreaterThanOrEqual(elapsedTime, 2.0)
  }

  func testFetchAttestations_fastExecution_appliesMinimumDelay() async {
    let startTime = Date()
    await viewModel.fetchAttestations()
    let elapsedTime = Date().timeIntervalSince(startTime)

    XCTAssertGreaterThanOrEqual(elapsedTime, 2.0)
    XCTAssertLessThan(elapsedTime, 2.5, "Should not take significantly longer than minimum delay")
  }

  func testFetchAttestations_slowExecution_noAdditionalDelay() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionClosure = { _ in
      try await Task.sleep(nanoseconds: 2_000_000_000)
    }

    viewModel = SetupViewModel()

    let startTime = Date()
    await viewModel.fetchAttestations()
    let elapsedTime = Date().timeIntervalSince(startTime)

    XCTAssertGreaterThanOrEqual(elapsedTime, 2.0)
    XCTAssertLessThan(elapsedTime, 4.5, "Should not add delay when execution is already slow")
  }

  func testFetchAttestations_moderateExecution_minimalAdditionalDelay() async {
    validateDeviceSecurityRequirementsUseCase.callAsFunctionClosure = { _ in
      try await Task.sleep(nanoseconds: 1_000_000_000)
    }

    viewModel = SetupViewModel()

    let startTime = Date()
    await viewModel.fetchAttestations()
    let elapsedTime = Date().timeIntervalSince(startTime)

    XCTAssertGreaterThanOrEqual(elapsedTime, 2.0)
    XCTAssertLessThan(elapsedTime, 2.5, "Should add minimal delay to reach 3 seconds")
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
  private let appId = "test-app-id"

  private func success() {
    userSession.context = mockContext
    viewModel = SetupViewModel()
  }
}

// swiftlint:enable implicitly_unwrapped_optional force_unwrapping force_cast
