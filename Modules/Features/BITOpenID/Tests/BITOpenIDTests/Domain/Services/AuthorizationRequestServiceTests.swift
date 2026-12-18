import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITJWT
@testable import BITOpenID
@testable import BITTestingCore

// swiftlint:disable force_unwrapping implicitly_unwrapped_optional

@Suite(.container)
final class AuthorizationRequestServiceTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    service = AuthorizationRequestService()
    createSuccessState()
  }

  // MARK: Internal

  @Test
  func fetch_success() async throws {
    repositorySpy.fetchFromReturnValue = authorizationRequestJWSMock

    let result = try await service.fetch(from: urlMock)

    #expect(urlParserSpy.parseCallsCount == 1)
    #expect(urlParserSpy.parseReceivedUrl == urlMock)
    #expect(repositorySpy.fetchFromCallsCount == 1)
    #expect(repositorySpy.fetchFromReceivedUrl == urlMock)
    #expect(authorizationRequestValidatorSpy.validateTransportCallsCount == 1)
    #expect(authorizationRequestValidatorSpy.validateTransportReceivedArguments?.jws == authorizationRequestJWSMock)
    #expect(authorizationRequestValidatorSpy.validateTransportReceivedArguments?.transport == .network)
    #expect(result.jws == authorizationRequestJWSMock)
    #expect(result.hasVerifiedQuery)
    #expect(result.query == authorizationRequestJWSMock.payload.verificationQueryPublicStatements.first?.payload.request.dcqlQuery)
  }

  @Test
  func fetch_objectWithOpenID4VPUrlAndValidClientId_returnsAuthorizationRequest() async throws {
    urlParserSpy.parseReturnValue = .openID4VP(url: urlMock, clientId: clientIdMock)

    let result = try await service.fetch(from: urlMock)

    #expect(result.jws == authorizationRequestJWSMock)
  }

  @Test
  func fetch_openID4VPWithMismatchedClientId_throwsInvalidError() async throws {
    urlParserSpy.parseReturnValue = .openID4VP(url: urlMock, clientId: "invalid")
    repositorySpy.fetchFromReturnValue = authorizationRequestJWSMock
    let responseUri = authorizationRequestJWSMock.payload.responseUri

    await #expect(throws: AuthorizationRequestError.invalid(responseURL: responseUri, state: stateMock, responseError: .invalidRequest)) {
      _ = try await service.fetch(from: urlMock)
    }
  }

  @Test
  func fetch_openID4VPWithVerifierAttestationClientId_returnsAuthorizationRequest() async throws {
    let verifierAttestationMock = AuthorizationRequestJWS.Mock.verifierAttestationPrefix
    urlParserSpy.parseReturnValue = .openID4VP(url: urlMock, clientId: verifierAttestationMock.payload.clientIdentifier.raw)
    repositorySpy.fetchFromReturnValue = verifierAttestationMock

    let result = try await service.fetch(from: urlMock)

    #expect(result.jws == verifierAttestationMock)
  }

  @Test
  func fetch_openID4VPWithMixedPrefixes_throwsInvalidError() async throws {
    let verifierAttestationMock = AuthorizationRequestJWS.Mock.verifierAttestationPrefix
    urlParserSpy.parseReturnValue = .openID4VP(url: urlMock, clientId: "decentralized_identifier:did:example:12345")
    repositorySpy.fetchFromReturnValue = verifierAttestationMock
    let responseUri = verifierAttestationMock.payload.responseUri

    await #expect(throws: AuthorizationRequestError.invalid(responseURL: responseUri, state: stateMock, responseError: .invalidRequest)) {
      _ = try await service.fetch(from: urlMock)
    }
  }

  @Test
  func fetch_validatorThrows_throwsInvalidError() async throws {
    authorizationRequestValidatorSpy.validateTransportThrowableError = TestingError.error
    let responseUri = authorizationRequestJWSMock.payload.responseUri

    await #expect(throws: AuthorizationRequestError.invalid(responseURL: responseUri, state: stateMock, responseError: .invalidRequest)) {
      _ = try await service.fetch(from: urlMock)
    }
    #expect(trustStatementValidatorSpy.validateForCallsCount == 0)
  }

  @Test
  func fetch_validatorThrowsVerifierAttestationNotSupported_throwsInvalidError() async throws {
    authorizationRequestValidatorSpy.validateTransportThrowableError = AuthorizationRequestValidationError.verifierAttestationNotSupported
    let responseUri = authorizationRequestJWSMock.payload.responseUri

    await #expect(throws: AuthorizationRequestError.invalid(responseURL: responseUri, state: stateMock, responseError: .invalidRequest)) {
      _ = try await service.fetch(from: urlMock)
    }
  }

  @Test
  func fetch_validatorThrowsTransactionDataNotSupported_throwsTransactionDataNotSupportedError() async throws {
    authorizationRequestValidatorSpy.validateTransportThrowableError = AuthorizationRequestValidationError.transactionDataNotSupported
    let responseUri = authorizationRequestJWSMock.payload.responseUri

    await #expect(throws: AuthorizationRequestError.transactionDataNotSupported(responseURL: responseUri, state: stateMock, responseError: .invalidRequest)) {
      _ = try await service.fetch(from: urlMock)
    }
  }

  @Test
  func fetch_urlParserThrowsInvalidRequestUrl_throwsInvalidRequestUrl() async throws {
    urlParserSpy.parseThrowableError = AuthorizationRequestUrlParserError.invalidRequestUrl

    await #expect(throws: AuthorizationRequestError.invalidRequestUrl) {
      _ = try await service.fetch(from: urlMock)
    }
  }

  @Test
  func fetch_repositoryThrowsAuthorizationRequestExpired_throwsExpired() async throws {
    repositorySpy.fetchFromThrowableError = OpenID4VPRepositoryError.authorizationRequestExpired

    await #expect(throws: AuthorizationRequestError.expired) {
      _ = try await service.fetch(from: urlMock)
    }
  }

  @Test
  func fetch_repositoryThrowsAuthorizationRequestNotFound_throwsAuthorizationRequestNotFound() async throws {
    repositorySpy.fetchFromThrowableError = OpenID4VPRepositoryError.authorizationRequestNotFound

    await #expect(throws: AuthorizationRequestError.notFound) {
      _ = try await service.fetch(from: urlMock)
    }
  }

  @Test
  func fetch_repositoryThrowsNoConnection_throwsNoInternetConnection() async throws {
    repositorySpy.fetchFromThrowableError = OpenID4VPRepositoryError.noConnection

    await #expect(throws: AuthorizationRequestError.noInternetConnection) {
      _ = try await service.fetch(from: urlMock)
    }
  }

  @Test
  func fetch_repositoryThrowsDecodingError_throwsInvalidError() async throws {
    repositorySpy.fetchFromThrowableError = DecodingError.dataCorrupted(
      DecodingError.Context(codingPath: [], debugDescription: "test error"))

    await #expect(throws: AuthorizationRequestError.invalid(responseURL: nil, state: nil, responseError: .invalidRequest)) {
      _ = try await service.fetch(from: urlMock)
    }
  }

  @Test(arguments: [AuthorizationRequestDecodingError.missingDcqlQuery, .verifiedAndNotVerifiedQueryPresent])
  func fetch_decodingError_throws(_ error: AuthorizationRequestDecodingError) async {
    repositorySpy.fetchFromThrowableError = error

    await #expect(throws: error) {
      _ = try await service.fetch(from: urlMock)
    }
    #expect(!authorizationRequestValidatorSpy.validateTransportCalled)
  }

  @Test(arguments: [AuthorizationRequestJWS.Mock.sampleWithoutVerifiedQuery, .Mock.mismatchingStatement, .Mock.invalidStatement])
  func fetch_unverifiedInlineQuery_usesRequestQuery(_ request: AuthorizationRequestJWS) async throws {
    repositorySpy.fetchFromReturnValue = request

    let result = try await service.fetch(from: urlMock)

    #expect(!result.hasVerifiedQuery)
    #expect(result.query.query === request.payload.dcqlQuery?.query)
    #expect(trustStatementValidatorSpy.validateForCallsCount == 0)
  }

  @Test
  func fetch_matchingInlineQuery_isVerified() async throws {
    repositorySpy.fetchFromReturnValue = .Mock.matchingQuery

    let result = try await service.fetch(from: urlMock)

    #expect(result.hasVerifiedQuery)
    #expect(trustStatementValidatorSpy.validateForCallsCount == 1)
  }

  @Test(arguments: [AuthorizationRequestJWS.Mock.matchingQuery, .Mock.inlineQueryWithMultipleStatements])
  func fetch_invalidStatements_markInlineQueryUnverified(_ request: AuthorizationRequestJWS) async throws {
    repositorySpy.fetchFromReturnValue = request
    trustStatementValidatorSpy.validateForThrowingError = JWSSignatureValidatorError.invalidSignature

    let result = try await service.fetch(from: urlMock)

    #expect(!result.hasVerifiedQuery)
    #expect(result.query.query === request.payload.dcqlQuery?.query)
    #expect(trustStatementValidatorSpy.validateForCallsCount == 1)
    #expect(trustStatementValidatorSpy.validateForReceivedSubjectDid == request.payload.clientIdentifier.clientId)
  }

  @Test(arguments: [AuthorizationRequestJWS.Mock.sample, .Mock.scopeWithMultipleStatements])
  func fetch_scopeWithInvalidStatements_returnsFirstScopeMatchUnverified(_ request: AuthorizationRequestJWS) async throws {
    let matchingStatements = request.payload.verificationQueryPublicStatements.filter { $0.payload.request.scope == request.payload.scope }
    let firstMatch = try #require(matchingStatements.first)
    repositorySpy.fetchFromReturnValue = request
    trustStatementValidatorSpy.validateForThrowingError = JWSSignatureValidatorError.invalidSignature

    let result = try await service.fetch(from: urlMock)

    #expect(!result.hasVerifiedQuery)
    #expect(result.query.query === firstMatch.payload.request.dcqlQuery.query)
    #expect(trustStatementValidatorSpy.validateForCallsCount == matchingStatements.count)
  }

  @Test
  func fetch_oneMatchingStatement_usesRequestQuery() async throws {
    let request = AuthorizationRequestJWS.Mock.inlineQueryWithMultipleStatements
    repositorySpy.fetchFromReturnValue = request

    let result = try await service.fetch(from: urlMock)

    #expect(result.hasVerifiedQuery)
    #expect(result.query.query === request.payload.dcqlQuery?.query)
    #expect(trustStatementValidatorSpy.validateForCallsCount == 1)
  }

  @Test
  func fetch_scope_usesValidStatement() async throws {
    let request = AuthorizationRequestJWS.Mock.scopeWithMultipleStatements
    let expected = try #require(AuthorizationRequestJWS.Mock.matchingQuery.payload.dcqlQuery)
    let verificationDate = Date(timeIntervalSince1970: 1_750_000_000)
    trustStatementValidatorSpy.validateForClosure = { statement, _ in
      if let expiration = statement.payload.expiredAt, expiration < verificationDate { throw TrustStatementValidatorError.validationFailed }
    }
    repositorySpy.fetchFromReturnValue = request

    let result = try await service.fetch(from: urlMock)

    #expect(result.hasVerifiedQuery)
    #expect(result.query == expected)
    #expect(trustStatementValidatorSpy.validateForCallsCount == 2)
  }

  @Test
  func resolveQuery_proximityUsesInlineQuery() async throws {
    let request = AuthorizationRequestJWS.Mock.inlineQueryWithMultipleStatements
    let expected = try #require(request.payload.dcqlQuery)

    let query = try await service.resolveQuery(for: request, transport: .proximity)

    #expect(query.query === expected.query)
    #expect(authorizationRequestValidatorSpy.validateTransportReceivedArguments?.transport == .proximity)
    #expect(trustStatementValidatorSpy.validateForCallsCount == 0)
  }

  @Test
  func resolveQuery_missingState_throwsInvalidState() async {
    await #expect(throws: AuthorizationRequestValidationError.invalidState) {
      _ = try await service.resolveQuery(for: .Mock.missingState, transport: .network)
    }
  }

  @Test
  func resolveQuery_missingStateWithDcApiResponseMode_usesInlineQuery() async throws {
    let request = AuthorizationRequestJWS.Mock.missingStateDcApi
    let query = try await service.resolveQuery(for: request, transport: .proximity)

    #expect(query.query === request.payload.dcqlQuery?.query)
  }

  @Test
  func decline_passesArgumentsAndReturnsResponse() async throws {
    let error = AuthorizationResponseErrorBody.Code.accessDenied
    let expectedResponse = PresentationResponse(redirectUri: urlMock)
    repositorySpy.declineUrlStateWithReturnValue = expectedResponse

    let response = try await service.decline(url: urlMock, state: stateMock, with: error)

    #expect(repositorySpy.declineUrlStateWithCallsCount == 1)
    #expect(repositorySpy.declineUrlStateWithReceivedArguments?.url == urlMock)
    #expect(repositorySpy.declineUrlStateWithReceivedArguments?.error == error)
    #expect(repositorySpy.declineUrlStateWithReceivedArguments?.state == stateMock)
    #expect(response == expectedResponse)
  }

  @Test
  func decline_repositoryThrowsError_rethrowsError() async throws {
    repositorySpy.declineUrlStateWithThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await service.decline(url: urlMock, state: stateMock, with: .accessDenied)
    }
  }

  // MARK: Private

  private let urlMock = URL(string: "https://eid.admin.ch/response")!
  private let clientIdMock = "did:example:12345"
  private let stateMock = "1234"
  private let authorizationRequestJWSMock = AuthorizationRequestJWS.Mock.sample

  private var urlParserSpy: AuthorizationRequestUrlParserProtocolSpy!
  private var repositorySpy: OpenID4VPRepositoryProtocolSpy!
  private var authorizationRequestValidatorSpy: AuthorizationRequestValidatorProtocolSpy!
  private let trustStatementValidatorSpy = TrustStatementValidatorProtocolSpy<VerificationQueryPublicStatementJWT>()
  private var service: AuthorizationRequestService!

  private func registerMocks() {
    let urlParserSpy = AuthorizationRequestUrlParserProtocolSpy()
    self.urlParserSpy = urlParserSpy
    let repositorySpy = OpenID4VPRepositoryProtocolSpy()
    self.repositorySpy = repositorySpy
    let authorizationRequestValidatorSpy = AuthorizationRequestValidatorProtocolSpy()
    self.authorizationRequestValidatorSpy = authorizationRequestValidatorSpy

    Container.shared.authorizationRequestUrlParser.register { urlParserSpy }
    Container.shared.openID4VPRepository.register { repositorySpy }
    Container.shared.authorizationRequestValidator.register { authorizationRequestValidatorSpy }
    Container.shared.trustStatementValidator.register { [trustStatementValidatorSpy] in trustStatementValidatorSpy }
  }

  private func createSuccessState() {
    urlParserSpy.parseReturnValue = .https(urlMock)
    repositorySpy.fetchFromReturnValue = authorizationRequestJWSMock
  }
}
