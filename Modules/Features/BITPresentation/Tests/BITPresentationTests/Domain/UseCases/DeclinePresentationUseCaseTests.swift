// swiftlint: disable implicitly_unwrapped_optional force_unwrapping
import FactoryKit
import XCTest
@testable import BITActivity
@testable import BITNetworking
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore

// MARK: - DeclinePresentationUseCaseTests

final class DeclinePresentationUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    let authorizationRequestServiceSpy = AuthorizationRequestServiceProtocolSpy()
    self.authorizationRequestServiceSpy = authorizationRequestServiceSpy
    let activityServiceSpy = ActivityServiceProtocolSpy()
    self.activityServiceSpy = activityServiceSpy
    let proximityRepository = ProximityPresentationRepositoryProtocolSpy()
    self.proximityRepository = proximityRepository
    Container.shared.authorizationRequestService.register { authorizationRequestServiceSpy }
    Container.shared.activityService.register { activityServiceSpy }
    Container.shared.proximityPresentationRepository.register { proximityRepository }
    useCase = DeclinePresentationUseCase()
  }

  @MainActor
  func testExecute_passesArguments() async throws {
    let redirect = PresentationResponse(redirectUri: URL(string: "https://verifier.ch"))
    authorizationRequestServiceSpy.declineUrlStateWithReturnValue = redirect

    let response = try await useCase(context: contextMock)

    XCTAssertEqual(response, redirect)
    XCTAssertEqual(authorizationRequestServiceSpy.declineUrlStateWithCallsCount, 1)
    XCTAssertEqual(authorizationRequestServiceSpy.declineUrlStateWithReceivedArguments?.url, contextMock.authorizationRequest.responseUri)
    XCTAssertEqual(authorizationRequestServiceSpy.declineUrlStateWithReceivedArguments?.error, .accessDenied)
    XCTAssertEqual(authorizationRequestServiceSpy.declineUrlStateWithReceivedArguments?.state, "1234")

    XCTAssertEqual(activityServiceSpy.createCredentialIdCallsCount, 1)
    XCTAssertEqual(activityServiceSpy.createCredentialIdReceivedArguments?.activity.type, .presentationDeclined)
    XCTAssertEqual(activityServiceSpy.createCredentialIdReceivedArguments?.credentialId, contextMock.selectedCredential?.id)
  }

  @MainActor
  func testExecute_serviceThrows_throwsError() async throws {
    authorizationRequestServiceSpy.declineUrlStateWithThrowableError = TestingError.error

    do {
      _ = try await useCase(context: contextMock)
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
      XCTAssertEqual(activityServiceSpy.createCredentialIdCallsCount, 0)
    }
  }

  @MainActor
  func testExecute_serviceThrowsNoConnection_DoesNotCreateActivity() async throws {
    authorizationRequestServiceSpy.declineUrlStateWithThrowableError = NetworkError(status: .noConnection)

    do {
      _ = try await useCase(context: contextMock)
    } catch {
      XCTAssertEqual((error as? NetworkError)?.status, .noConnection)
      XCTAssertEqual(activityServiceSpy.createCredentialIdCallsCount, 0)
    }
  }

  @MainActor
  func testExecute_serviceThrowsHttpNetworkError_CreatesActivity() async throws {
    authorizationRequestServiceSpy.declineUrlStateWithThrowableError = NetworkError(status: .badRequest)

    do {
      _ = try await useCase(context: contextMock)
    } catch {
      XCTAssertEqual((error as? NetworkError)?.status, .badRequest)
      XCTAssertEqual(activityServiceSpy.createCredentialIdCallsCount, 1)
      XCTAssertEqual(activityServiceSpy.createCredentialIdReceivedArguments?.activity.type, .presentationDeclined)
      XCTAssertEqual(activityServiceSpy.createCredentialIdReceivedArguments?.credentialId, contextMock.selectedCredential?.id)
    }
  }

  @MainActor
  func testExecute_serviceThrowsPresentationResponseValidationError_CreatesActivity() async throws {
    authorizationRequestServiceSpy.declineUrlStateWithThrowableError = PresentationResponseValidationError.invalidRedirectUri

    do {
      _ = try await useCase(context: contextMock)
      XCTFail("Expected PresentationResponseValidationError.invalidRedirectUri")
    } catch {
      XCTAssertEqual(error as? PresentationResponseValidationError, .invalidRedirectUri)
      XCTAssertEqual(activityServiceSpy.createCredentialIdCallsCount, 1)
      XCTAssertEqual(activityServiceSpy.createCredentialIdReceivedArguments?.activity.type, .presentationDeclined)
      XCTAssertEqual(activityServiceSpy.createCredentialIdReceivedArguments?.credentialId, contextMock.selectedCredential?.id)
    }
  }

  @MainActor
  func testExecute_Proximity_UsesRepositoryOnly() async throws {
    let proximityContext = AuthorizationRequestContext(
      authorizationRequestJWS: contextMock.authorizationRequestJWS,
      compatibleCredentials: contextMock.compatibleCredentials,
      transport: .proximity)
    proximityContext.selectedCredential = contextMock.selectedCredential

    let response = try await useCase(context: proximityContext)

    XCTAssertNil(response)
    XCTAssertTrue(proximityRepository.declineCalled)
    XCTAssertFalse(authorizationRequestServiceSpy.declineUrlStateWithCalled)
    XCTAssertEqual(activityServiceSpy.createCredentialIdCallsCount, 1)
    XCTAssertEqual(activityServiceSpy.createCredentialIdReceivedArguments?.activity.type, .presentationDeclined)
    XCTAssertEqual(activityServiceSpy.createCredentialIdReceivedArguments?.credentialId, contextMock.selectedCredential?.id)
  }

  // MARK: Private

  private let contextMock = AuthorizationRequestContext.Mock.vcSdJwtSample

  private var authorizationRequestServiceSpy: AuthorizationRequestServiceProtocolSpy!
  private var activityServiceSpy: ActivityServiceProtocolSpy!
  private var proximityRepository: ProximityPresentationRepositoryProtocolSpy!

  private var useCase: DeclinePresentationUseCase!
}
