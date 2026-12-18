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
  }

  @Test
  func call_multipleRequestedClaims_justRuns() async throws {
    let otherProtectedPointer: ClaimsPathPointer = [.index(0), .string(protectedClaim), .null]

    try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [pointer, otherProtectedPointer, otherPointer])

    #expect(trustStatementValidatorSpy.validateForCallsCount == 1)
  }

  @Test
  mutating func call_noProtectedClaims_justRuns() async throws {
    mockProtectedClaims([])

    try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [pointer])

    #expect(trustStatementValidatorSpy.validateForCallsCount == 0)
  }

  @Test
  func call_noRequestedClaims_justRuns() async throws {
    try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [])

    #expect(trustStatementValidatorSpy.validateForCallsCount == 0)
  }

  @Test
  func call_multipleVerificationAuthorizations_justRuns() async throws {
    let request = AuthorizationRequestJWS.Mock.multipleVerificationAuthorizations.payload
    trustStatementValidatorSpy.validateForClosure = { [trustStatementMock] statement, _ in
      if statement.payload == trustStatementMock.payload { throw TrustStatementValidatorError.validationFailed }
    }

    try await useCase(authorizationRequest: request, requestedClaims: [pointer])

    #expect(trustStatementValidatorSpy.validateForCallsCount == 3)
    #expect(trustStatementValidatorSpy.validateForReceivedTrustStatement?.payload.authorizedFields == [protectedClaim])
  }

  @Test
  func call_protectedClaimsWithoutTrustStatement_throws() async {
    let request = AuthorizationRequestJWS.Mock.sample

    await #expect(
      throws: ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification)
    {
      try await useCase(authorizationRequest: request.payload, requestedClaims: [pointer])
    }
  }

  @Test
  mutating func call_trustStatementHasOtherClaims_throws() async {
    mockProtectedClaims(["other"])

    await #expect(
      throws: ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification)
    {
      try await useCase(authorizationRequest: authorizationRequestMock, requestedClaims: [pointer, [.string("other")]])
    }
  }

  @Test
  func call_validatorThrows_throwsUnauthorizedVerification() async {
    trustStatementValidatorSpy.validateForThrowingError = TestingError.error

    await #expect(
      throws: ValidateVerificationAuthorizationTrustStatementUseCaseError.unauthorizedVerification)
    {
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

  private var useCase: ValidateVerificationAuthorizationTrustStatementUseCase!

  private var pointer: ClaimsPathPointer {
    [.string(protectedClaim)]
  }

  private var otherPointer: ClaimsPathPointer {
    [.string(otherClaim)]
  }

  private mutating func registerMocks() {
    let trustStatementValidatorSpy = TrustStatementValidatorProtocolSpy<ProtectedVerificationAuthorizationTrustStatementJWT>()

    self.trustStatementValidatorSpy = trustStatementValidatorSpy
    let protectedClaims = [protectedClaim]

    Container.shared.trustStatementValidator.register { trustStatementValidatorSpy }
    Container.shared.protectedVerificationClaims.register { protectedClaims }
  }

  private mutating func mockProtectedClaims(_ claims: [String]? = nil) {
    let protectedClaims = claims ?? [protectedClaim]
    Container.shared.protectedVerificationClaims.register { protectedClaims }
    useCase = ValidateVerificationAuthorizationTrustStatementUseCase()
  }
}
