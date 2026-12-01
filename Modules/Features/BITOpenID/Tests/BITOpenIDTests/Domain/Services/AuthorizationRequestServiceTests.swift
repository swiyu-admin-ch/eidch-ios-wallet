import FactoryKit
import XCTest
@testable import BITJWT
@testable import BITOpenID
@testable import BITTestingCore

// swiftlint:disable force_unwrapping implicitly_unwrapped_optional

final class AuthorizationRequestServiceTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    Container.shared.reset()
    registerMocks()
    service = AuthorizationRequestService()
    createSuccessState()
  }

  func testFetch_success() async throws {
    repositorySpy.fetchFromReturnValue = authorizationRequestJWSMock

    let result = try await service.fetch(from: urlMock)

    XCTAssertEqual(urlParserSpy.parseCallsCount, 1)
    XCTAssertEqual(urlParserSpy.parseReceivedUrl, urlMock)
    XCTAssertEqual(repositorySpy.fetchFromCallsCount, 1)
    XCTAssertEqual(repositorySpy.fetchFromReceivedUrl, urlMock)
    XCTAssertEqual(authorizationRequestValidatorSpy.validateTransportCallsCount, 1)
    XCTAssertEqual(authorizationRequestValidatorSpy.validateTransportReceivedArguments?.jws, authorizationRequestJWSMock)
    XCTAssertEqual(authorizationRequestValidatorSpy.validateTransportReceivedArguments?.transport, .network)
    XCTAssertEqual(result, authorizationRequestJWSMock)
  }

  func testFetch_objectWithOpenID4VPUrlAndValidClientId_returnsAuthorizationRequest() async throws {
    urlParserSpy.parseReturnValue = .openID4VP(url: urlMock, clientId: clientIdMock)

    let result = try await service.fetch(from: urlMock)

    XCTAssertEqual(result, authorizationRequestJWSMock)
  }

  func testFetch_openID4VPWithMismatchedClientId_throwsInvalidError() async throws {
    urlParserSpy.parseReturnValue = .openID4VP(url: urlMock, clientId: "invalid")
    repositorySpy.fetchFromReturnValue = authorizationRequestJWSMock
    let service = try XCTUnwrap(service)
    let urlMock = urlMock
    let responseUri = authorizationRequestJWSMock.payload.responseUri

    await XCTAssertThrowsErrorAsync(try await service.fetch(from: urlMock)) { error in
      XCTAssertEqual(error as? AuthorizationRequestError, .invalid(responseURL: responseUri, state: stateMock, responseError: .invalidRequest))
    }
  }

  func testFetch_openID4VPWithVerifierAttestationClientId_returnsAuthorizationRequest() async throws {
    let verifierAttestationMock = AuthorizationRequestJWS.Mock.verifierAttestationPrefix
    urlParserSpy.parseReturnValue = .openID4VP(url: urlMock, clientId: verifierAttestationMock.payload.clientIdentifier.raw)
    repositorySpy.fetchFromReturnValue = verifierAttestationMock

    let result = try await service.fetch(from: urlMock)

    XCTAssertEqual(result, verifierAttestationMock)
  }

  func testFetch_openID4VPWithMixedPrefixes_throwsInvalidError() async throws {
    let verifierAttestationMock = AuthorizationRequestJWS.Mock.verifierAttestationPrefix
    urlParserSpy.parseReturnValue = .openID4VP(url: urlMock, clientId: "decentralized_identifier:did:example:12345")
    repositorySpy.fetchFromReturnValue = verifierAttestationMock
    let service = try XCTUnwrap(service)
    let urlMock = urlMock
    let responseUri = verifierAttestationMock.payload.responseUri

    await XCTAssertThrowsErrorAsync(try await service.fetch(from: urlMock)) { error in
      XCTAssertEqual(error as? AuthorizationRequestError, .invalid(responseURL: responseUri, state: stateMock, responseError: .invalidRequest))
    }
  }

  func testFetch_validatorThrows_throwsInvalidError() async throws {
    authorizationRequestValidatorSpy.validateTransportThrowableError = TestingError.error
    let service = try XCTUnwrap(service)
    let urlMock = urlMock
    let responseUri = authorizationRequestJWSMock.payload.responseUri

    await XCTAssertThrowsErrorAsync(try await service.fetch(from: urlMock)) { error in
      XCTAssertEqual(error as? AuthorizationRequestError, .invalid(responseURL: responseUri, state: stateMock, responseError: .invalidRequest))
    }
  }

  func testFetch_validatorThrowsVerifierAttestationNotSupported_throwsInvalidError() async throws {
    authorizationRequestValidatorSpy.validateTransportThrowableError = AuthorizationRequestValidationError.verifierAttestationNotSupported
    let service = try XCTUnwrap(service)
    let urlMock = urlMock
    let responseUri = authorizationRequestJWSMock.payload.responseUri

    await XCTAssertThrowsErrorAsync(try await service.fetch(from: urlMock)) { error in
      XCTAssertEqual(error as? AuthorizationRequestError, .invalid(responseURL: responseUri, state: stateMock, responseError: .invalidRequest))
    }
  }

  func testFetch_validatorThrowsTransactionDataNotSupported_throwsTransactionDataNotSupportedError() async throws {
    authorizationRequestValidatorSpy.validateTransportThrowableError = AuthorizationRequestValidationError.transactionDataNotSupported
    let service = try XCTUnwrap(service)
    let urlMock = urlMock
    let responseUri = authorizationRequestJWSMock.payload.responseUri

    await XCTAssertThrowsErrorAsync(try await service.fetch(from: urlMock)) { error in
      XCTAssertEqual(error as? AuthorizationRequestError, .transactionDataNotSupported(responseURL: responseUri, state: stateMock, responseError: .invalidRequest))
    }
  }

  func testFetch_urlParserThrowsInvalidRequestUrl_throwsInvalidRequestUrl() async throws {
    urlParserSpy.parseThrowableError = AuthorizationRequestUrlParserError.invalidRequestUrl
    let service = try XCTUnwrap(service)
    let urlMock = urlMock

    await XCTAssertThrowsErrorAsync(try await service.fetch(from: urlMock)) { error in
      XCTAssertEqual(error as? AuthorizationRequestError, .invalidRequestUrl)
    }
  }

  func testFetch_repositoryThrowsAuthorizationRequestExpired_throwsExpired() async throws {
    repositorySpy.fetchFromThrowableError = OpenID4VPRepositoryError.authorizationRequestExpired
    let service = try XCTUnwrap(service)
    let urlMock = urlMock

    await XCTAssertThrowsErrorAsync(try await service.fetch(from: urlMock)) { error in
      XCTAssertEqual(error as? AuthorizationRequestError, .expired)
    }
  }

  func testFetch_repositoryThrowsAuthorizationRequestNotFound_throwsAuthorizationRequestNotFound() async throws {
    repositorySpy.fetchFromThrowableError = OpenID4VPRepositoryError.authorizationRequestNotFound
    let service = try XCTUnwrap(service)
    let urlMock = urlMock

    await XCTAssertThrowsErrorAsync(try await service.fetch(from: urlMock)) { error in
      XCTAssertEqual(error as? AuthorizationRequestError, .notFound)
    }
  }

  func testFetch_repositoryThrowsNoConnection_throwsNoInternetConnection() async throws {
    repositorySpy.fetchFromThrowableError = OpenID4VPRepositoryError.noConnection

    await XCTAssertThrowsErrorAsync(try await service.fetch(from: urlMock)) { error in
      XCTAssertEqual(error as? AuthorizationRequestError, .noInternetConnection)
    }
  }

  func testFetch_repositoryThrowsDecodingError_throwsInvalidError() async throws {
    repositorySpy.fetchFromThrowableError = DecodingError.dataCorrupted(
      DecodingError.Context(codingPath: [], debugDescription: "test error"))
    let service = try XCTUnwrap(service)
    let urlMock = urlMock

    await XCTAssertThrowsErrorAsync(try await service.fetch(from: urlMock)) { error in
      XCTAssertEqual(
        error as? AuthorizationRequestError,
        .invalid(responseURL: nil, state: nil, responseError: .invalidRequest))
    }
  }

  func testDecline_passesArgumentsAndReturnsResponse() async throws {
    let error = AuthorizationResponseErrorBody.Code.accessDenied
    let responseUri = try XCTUnwrap(authorizationRequestJWSMock.payload.responseUri)
    let expectedResponse = PresentationResponse(redirectUri: urlMock)
    repositorySpy.declineUrlStateWithReturnValue = expectedResponse

    let response = try await service.decline(url: responseUri, state: stateMock, with: error)

    XCTAssertEqual(repositorySpy.declineUrlStateWithCallsCount, 1)
    XCTAssertEqual(repositorySpy.declineUrlStateWithReceivedArguments?.url, urlMock)
    XCTAssertEqual(repositorySpy.declineUrlStateWithReceivedArguments?.error, error)
    XCTAssertEqual(repositorySpy.declineUrlStateWithReceivedArguments?.state, stateMock)
    XCTAssertEqual(response, expectedResponse)
  }

  func testDecline_repositoryThrowsError_rethrowsError() async throws {
    repositorySpy.declineUrlStateWithThrowableError = TestingError.error
    let responseUri = try XCTUnwrap(authorizationRequestJWSMock.payload.responseUri)
    let service = try XCTUnwrap(service)

    await XCTAssertThrowsErrorAsync(try await service.decline(url: responseUri, state: stateMock, with: .accessDenied)) { error in
      XCTAssertEqual(error as? TestingError, .error)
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
  }

  private func createSuccessState() {
    urlParserSpy.parseReturnValue = .https(urlMock)
    repositorySpy.fetchFromReturnValue = authorizationRequestJWSMock
  }
}
