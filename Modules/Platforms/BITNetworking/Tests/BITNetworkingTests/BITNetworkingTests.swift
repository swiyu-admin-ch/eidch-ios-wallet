import FactoryKit
import Moya
import XCTest
@testable import BITNetworking

final class Tests: XCTestCase {

  // MARK: Internal

  enum FakeAPI: TargetType {
    case someEndpoint

    // MARK: Internal

    // swiftlint:disable force_unwrapping
    var baseURL: URL {
      URL(string: "http://localhost")!
    }

    var path: String {
      "/"
    }

    var method: Moya.Method {
      .get
    }

    var task: Moya.Task {
      .requestPlain
    }

    var headers: [String: String]? {
      nil
    }

    var sampleData: Data {
      "{\"name\": \"John\"}".data(using: .utf8)!
    }
    // swiftlint:enable force_unwrapping

  }

  struct FakeModel: Decodable {
    var name: String
  }

  override func setUp() {
    NetworkContainer.shared.reset()
    NetworkContainer.shared.stubClosure.register(factory: {
      { _ in .immediate }
    })
  }

  func test_decodeRequest() async throws {
    let object: FakeModel = try await NetworkService().request(FakeAPI.someEndpoint)
    XCTAssertEqual(object.name, "John")
  }

  func test_responseRequest() async throws {
    let object: (FakeModel, Response) = try await NetworkService().request(FakeAPI.someEndpoint)
    XCTAssertEqual(object.0.name, "John")
    XCTAssertEqual(object.1.statusCode, 200)
  }

  func test_apiError500() async throws {
    NetworkContainer.shared.endpointClosure.register {
      .networkResponse(500, Data())
    }

    do {
      let _: (FakeModel, Response) = try await NetworkService().request(FakeAPI.someEndpoint)
    } catch {
      guard let error = error as? NetworkError else { return XCTFail("Expected a NetworkError.") }
      XCTAssertEqual(error.status, .internalServerError)
    }
  }

  func test_sessionUsesDefaultUserAgent() {
    let session = NetworkContainer.shared.session()
    let userAgent = session.sessionConfiguration.headers["User-Agent"]

    XCTAssertEqual(userAgent, "swiyuWallet")
  }

  func test_sessionUsesRegisteredUserAgent() {
    NetworkContainer.shared.userAgent.register { "swiyuSandboxWallet" }

    let session = NetworkContainer.shared.session()
    let userAgent = session.sessionConfiguration.headers["User-Agent"]

    XCTAssertEqual(userAgent, "swiyuSandboxWallet")
  }

  func test_sessionIsReusedForTheSameTimeout() {
    let session = NetworkContainer.shared.session()
    let otherSession = NetworkContainer.shared.session()

    XCTAssertTrue(session === otherSession)
  }

  func test_sessionIsNotSharedAcrossTimeouts() {
    let session = NetworkContainer.shared.session()
    let otherSession = NetworkContainer.shared.session(timeout: customTimeout)

    XCTAssertFalse(session === otherSession)
    XCTAssertEqual(session.sessionConfiguration.timeoutIntervalForResource, NetworkContainer.shared.timeoutIntervalForTotalRequest())
    XCTAssertEqual(otherSession.sessionConfiguration.timeoutIntervalForResource, customTimeout)
  }

  // MARK: Private

  private let customTimeout: TimeInterval = 15

}
