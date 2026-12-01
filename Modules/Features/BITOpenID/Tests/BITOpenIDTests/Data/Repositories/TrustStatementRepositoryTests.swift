// swiftlint: disable force_unwrapping implicitly_unwrapped_optional
import BITCore
import BITNetworking
import FactoryKit
import XCTest
@testable import BITJWT
@testable import BITOpenID
@testable import BITSdJWT
@testable import BITTestingCore

// MARK: - TrustStatementRepositoryTests

final class TrustStatementRepositoryTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    Container.shared.reset()
    registerMocks()
    createSuccessState()
    repository = TrustStatementRepository()
  }

  func testFetchProtectedIssuanceTrustListStatement_success_returnsStatement() async throws {
    mockResponse(code: 200, data: ProtectedIssuanceTrustListStatementJWT.Mock.rawJWSData)

    let trustStatement = try await repository.fetchProtectedIssuanceTrustListStatement(for: subjectDidMock)

    XCTAssertEqual(mapperSpy.mapDidCallsCount, 1)
    XCTAssertEqual(mapperSpy.mapDidReceivedDid, subjectDidMock)
    XCTAssertEqual(trustStatement, protectedIssuanceTrustListStatementMock)
  }

  func testFetchProtectedIssuanceTrustListStatement_decodingError_throwsError() async throws {
    var mutableJwsDecoderMock = makeJwsDecoderMock()
    mutableJwsDecoderMock.throwingError = TestingError.error
    let jwsDecoderMock = mutableJwsDecoderMock
    Container.shared.jwsDecoder.register { jwsDecoderMock }
    repository = TrustStatementRepository()
    mockResponse(code: 200, data: ProtectedIssuanceTrustListStatementJWT.Mock.rawJWSData)

    do {
      _ = try await repository.fetchProtectedIssuanceTrustListStatement(for: subjectDidMock)
      XCTFail("Should have thrown an error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testFetchProtectedIssuanceTrustListStatement_urlMapperThrows_throwsError() async throws {
    mapperSpy.mapDidThrowableError = TestingError.error
    mockResponse(code: 200, data: ProtectedIssuanceTrustListStatementJWT.Mock.rawJWSData)

    do {
      _ = try await repository.fetchProtectedIssuanceTrustListStatement(for: subjectDidMock)
      XCTFail("Should have thrown an error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testFetchProtectedIssuanceTrustListStatement_serverError_throwsServerError() async throws {
    mockResponse(code: 500)

    do {
      _ = try await repository.fetchProtectedIssuanceTrustListStatement(for: subjectDidMock)
      XCTFail("Should have thrown an error")
    } catch {
      guard let error = error as? NetworkError else { return XCTFail("Expected a NetworkError") }
      XCTAssertEqual(error.status, .internalServerError)
    }
  }

  // MARK: Private

  private let urlMock = URL(string: "some://url")!
  private let trustRegistryURLMock = URL(string: "https://example.com")!
  private let subjectDidMock = "did:example:subject"
  private let protectedIssuanceTrustListStatementMock = ProtectedIssuanceTrustListStatementJWT.Mock.sample

  private var mapperSpy: TrustRegistryUrlMapperProtocolSpy!
  private var repository: TrustStatementRepository!

  private func registerMocks() {
    NetworkContainer.shared.reset()
    NetworkContainer.shared.stubClosure.register {
      { _ in .immediate }
    }

    let mapperSpy = TrustRegistryUrlMapperProtocolSpy()
    self.mapperSpy = mapperSpy
    let jwsDecoderMock = makeJwsDecoderMock()

    Container.shared.trustRegistryUrlMapper.register { mapperSpy }
    Container.shared.jwsDecoder.register { jwsDecoderMock }
  }

  private func createSuccessState() {
    mapperSpy.mapDidReturnValue = trustRegistryURLMock
  }

  private func makeJwsDecoderMock() -> JWSDecoderMock<ProtectedIssuanceTrustListStatementJWT> {
    var jwsDecoderMock = JWSDecoderMock(
      jwt: protectedIssuanceTrustListStatementMock.payload,
      rawPayload: protectedIssuanceTrustListStatementMock.rawPayload,
      expectedInput: ProtectedIssuanceTrustListStatementJWT.Mock.rawJWS)
    jwsDecoderMock.header = protectedIssuanceTrustListStatementMock.header
    return jwsDecoderMock
  }

  private func mockResponse(code: Int, data: Data = Data()) {
    NetworkContainer.shared.endpointClosure.register {
      .networkResponse(code, data)
    }
  }
}
