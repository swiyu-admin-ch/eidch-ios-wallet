// swiftlint:disable implicitly_unwrapped_optional force_unwrapping

import BITClaimsPathPointer
import FactoryKit
import Foundation
import Testing
@testable import BITOpenID
@testable import BITTestingCore

@Suite(.container)
struct ValidateVerificationAuthorizationTrustStatementUseCaseTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    useCase = ValidateVerificationAuthorizationTrustStatementUseCase()
  }

  // MARK: Internal

  @Test
  func call_protectedClaims_justRuns() async throws {
    try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [pointer])

    #expect(trustStatementValidatorSpy.validateForCallsCount == 1)
    #expect(trustStatementValidatorSpy.validateForReceivedTrustStatement?.payload == trustStatementMock.payload)
    #expect(trustStatementValidatorSpy.validateForReceivedSubjectDid == clientId)
    #expect(!authorizationRequestServiceSpy.declineUrlStateWithCalled)
  }

  @Test
  func call_multipleRequestedClaims_justRuns() async throws {
    let otherProtectedPointer: ClaimsPathPointer = [.index(0), .string(protectedClaim), .null]

    try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [pointer, otherProtectedPointer, otherPointer])

    #expect(trustStatementValidatorSpy.validateForCallsCount == 1)
    #expect(!authorizationRequestServiceSpy.declineUrlStateWithCalled)
  }

  @Test
  mutating func call_noProtectedClaims_justRuns() async throws {
    mockProtectedClaims([])

    try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [pointer])

    #expect(trustStatementValidatorSpy.validateForCallsCount == 0)
    #expect(!authorizationRequestServiceSpy.declineUrlStateWithCalled)
  }

  @Test
  func call_noRequestedClaims_justRuns() async throws {
    try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [])

    #expect(trustStatementValidatorSpy.validateForCallsCount == 0)
    #expect(!authorizationRequestServiceSpy.declineUrlStateWithCalled)
  }

  @Test
  func call_protectedClaimsWithoutTrustStatement_throws() async {
    let jws = AuthorizationRequestJWS.Mock.sample

    await #expect(
      throws: ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification())
    {
      try await useCase(authorizationRequest: jws.payload, requestedClaims: [pointer])
    }
    #expect(authorizationRequestServiceSpy.declineUrlStateWithCallsCount == 1)
    #expect(authorizationRequestServiceSpy.declineUrlStateWithReceivedArguments?.url == URL(string: "https://eid.admin.ch/response"))
    #expect(authorizationRequestServiceSpy.declineUrlStateWithReceivedArguments?.error == .accessDenied)
    #expect(authorizationRequestServiceSpy.declineUrlStateWithReceivedArguments?.state == "1234")
  }

  @Test
  mutating func call_trustStatementHasOtherClaims_throws() async {
    mockProtectedClaims(["other"])

    await #expect(
      throws: ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification())
    {
      try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [pointer, [.string("other")]])
    }
    #expect(authorizationRequestServiceSpy.declineUrlStateWithCallsCount == 1)
  }

  @Test
  func call_validatorThrows_throwsUnauthorizedVerification() async {
    trustStatementValidatorSpy.validateForThrowingError = TestingError.error

    await #expect(
      throws: ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification())
    {
      try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [pointer])
    }
    #expect(authorizationRequestServiceSpy.declineUrlStateWithCallsCount == 1)
  }

  @Test
  func call_declineThrows_ignoresDeclineError() async {
    trustStatementValidatorSpy.validateForThrowingError = TrustStatementValidatorError.validationFailed
    authorizationRequestServiceSpy.declineUrlStateWithThrowableError = TestingError.error

    await #expect(
      throws: ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification())
    {
      try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [pointer])
    }
    #expect(authorizationRequestServiceSpy.declineUrlStateWithCallsCount == 1)
  }

  @Test
  func call_declineWithPresentationResponse_throwsWithResponse() async {
    let presentationResponse = PresentationResponse(redirectUri: URL(string: "https://verifier.ch"))
    trustStatementValidatorSpy.validateForThrowingError = TrustStatementValidatorError.validationFailed
    authorizationRequestServiceSpy.declineUrlStateWithReturnValue = presentationResponse

    await #expect(
      throws: ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification(
        presentationResponse: presentationResponse))
    {
      try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [pointer])
    }
  }

  @Test
  func call_declineWithInvalidRedirectUri_throwsInvalidRedirectUri() async {
    trustStatementValidatorSpy.validateForThrowingError = TrustStatementValidatorError.validationFailed
    authorizationRequestServiceSpy.declineUrlStateWithThrowableError = PresentationResponseValidationError.invalidRedirectUri

    await #expect(throws: PresentationResponseValidationError.invalidRedirectUri) {
      try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [pointer])
    }
  }

  // MARK: Private

  private let protectedClaim = "field_1"
  private let otherClaim = "other"
  private let clientId = "did:example:12345"

  private var authorizationRequestMock: AuthorizationRequest = AuthorizationRequestJWS.Mock.sampleWithProtectedClaims.payload
  private let trustStatementMock = ProtectedVerificationAuthorizationTrustStatementJWT.Mock.sample

  private var trustStatementValidatorSpy: TrustStatementValidatorProtocolSpy<ProtectedVerificationAuthorizationTrustStatementJWT>!
  private var authorizationRequestServiceSpy: AuthorizationRequestServiceProtocolSpy!

  private var useCase: ValidateVerificationAuthorizationTrustStatementUseCase!

  private var pointer: ClaimsPathPointer {
    [.string(protectedClaim)]
  }

  private var otherPointer: ClaimsPathPointer {
    [.string(otherClaim)]
  }

  private mutating func registerMocks() {
    let trustStatementValidatorSpy = TrustStatementValidatorProtocolSpy<ProtectedVerificationAuthorizationTrustStatementJWT>()
    let authorizationRequestServiceSpy = AuthorizationRequestServiceProtocolSpy()

    self.trustStatementValidatorSpy = trustStatementValidatorSpy
    self.authorizationRequestServiceSpy = authorizationRequestServiceSpy
    let protectedClaims = [protectedClaim]

    Container.shared.trustStatementValidator.register { trustStatementValidatorSpy }
    Container.shared.authorizationRequestService.register { authorizationRequestServiceSpy }
    Container.shared.protectedVerificationClaims.register { protectedClaims }
  }

  private mutating func mockProtectedClaims(_ claims: [String]? = nil) {
    let protectedClaims = claims ?? [protectedClaim]
    Container.shared.protectedVerificationClaims.register { protectedClaims }
    useCase = ValidateVerificationAuthorizationTrustStatementUseCase()
  }
}
