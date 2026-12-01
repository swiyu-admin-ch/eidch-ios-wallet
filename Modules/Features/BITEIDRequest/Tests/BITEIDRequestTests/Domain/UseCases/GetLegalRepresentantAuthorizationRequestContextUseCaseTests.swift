import FactoryKit
import XCTest
@testable import BITEIDRequest
@testable import BITInvitation
@testable import BITPresentation
@testable import BITTestingCore

// swiftlint:disable implicitly_unwrapped_optional force_unwrapping

final class GetLegalRepresentantAuthorizationRequestContextUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()

    Container.shared.reset()
    registerMocks()
    useCase = GetLegalRepresentantAuthorizationRequestContextUseCase()
    setupSuccessState()
  }

  func testExecute_success() async throws {
    let context = try await useCase.execute(for: caseIdMock)

    XCTAssertEqual(context.authorizationRequest, contextMock.authorizationRequest)
    XCTAssertEqual(verificationService.getURLForReceivedCaseId, caseIdMock)
    XCTAssertEqual(verificationService.getURLForCallsCount, 1)
    XCTAssertEqual(fetchAuthorizationRequestUseCase.callAsFunctionUrlReceivedUrl, verifierLinkMock)
    XCTAssertEqual(fetchAuthorizationRequestUseCase.callAsFunctionUrlCallsCount, 1)
  }

  func testExecute_serviceFailure_expectError() async throws {
    verificationService.getURLForThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(for: caseIdMock)
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testExecute_requestUseCaseFailure_expectError() async throws {
    fetchAuthorizationRequestUseCase.callAsFunctionUrlThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(for: caseIdMock)
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  // MARK: Private

  private let caseIdMock = "caseId"
  private let contextMock = AuthorizationRequestContext.Mock.vcSdJwtSample
  private let verifierLinkMock = URL(string: "https://example.com")!

  private var useCase: GetLegalRepresentantAuthorizationRequestContextUseCase!

  private var verificationService: LegalRepresentantVerificationServiceProtocolSpy!
  private var fetchAuthorizationRequestUseCase: FetchAuthorizationRequestUseCaseProtocolSpy!

  private func setupSuccessState() {
    fetchAuthorizationRequestUseCase.callAsFunctionUrlReturnValue = contextMock
    verificationService.getURLForReturnValue = verifierLinkMock
  }

  private func registerMocks() {
    let verificationService = LegalRepresentantVerificationServiceProtocolSpy()
    self.verificationService = verificationService
    let fetchAuthorizationRequestUseCase = FetchAuthorizationRequestUseCaseProtocolSpy()
    self.fetchAuthorizationRequestUseCase = fetchAuthorizationRequestUseCase

    Container.shared.legalRepresentantVerificationService.register { verificationService }
    Container.shared.fetchAuthorizationRequestUseCase.register { fetchAuthorizationRequestUseCase }
  }

}
