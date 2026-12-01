// swiftlint:disable implicitly_unwrapped_optional force_unwrapping
import FactoryKit
import Spyable
import XCTest
@testable import BITAnyCredentialFormat
@testable import BITOca
@testable import BITOpenID
@testable import BITTestingCore

final class FetchVcMetadataUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    Container.shared.reset()
    registerMocks()
    useCase = FetchVcMetadataUseCase()
  }

  func testExecute_vcSdJwt_returnsVcSchemaAndOcaBundle() async throws {
    success(format: .vcSdJwt)

    let (vcSchema, ocaBundle) = try await useCase.execute(anyCredential: anyCredentialSpy)

    XCTAssertEqual(vcSchema, vcSdJwtJsonSchemaMock)
    XCTAssertEqual(ocaBundle, vcSdJwtOcaBundleMock)
  }

  func testExecute_vcSdJwt_argumentsPassed() async throws {
    success(format: .vcSdJwt)

    _ = try await useCase.execute(anyCredential: anyCredentialSpy)

    XCTAssertEqual(fetchVcMetadataForVcSdJwtUseCaseSpy.executeAnyCredentialReceivedAnyCredential?.raw, anyCredentialSpy.raw)
    XCTAssertEqual(jsonSchemaValidatorSpy.validateJsonWithReceivedArguments?.json.keys.count, 1)
    XCTAssertEqual(jsonSchemaValidatorSpy.validateJsonWithReceivedArguments?.json.keys.first, keyMock)
    XCTAssertEqual(jsonSchemaValidatorSpy.validateJsonWithReceivedArguments?.jsonSchema, vcSdJwtJsonSchemaMock)
  }

  func testExecute_vcSdJwtNilVcSchemaAndNilOca_returnsNil() async throws {
    success(format: .vcSdJwt)
    fetchVcMetadataForVcSdJwtUseCaseSpy.executeAnyCredentialReturnValue = (nil, nil)

    let (vcSchema, ocaBundle) = try await useCase.execute(anyCredential: anyCredentialSpy)

    XCTAssertNil(vcSchema)
    XCTAssertNil(ocaBundle)
    XCTAssertFalse(jsonSchemaValidatorSpy.validateJsonWithCalled)
  }

  func testExecute_vcSdJwtNilVcSchema_returnsOcaBundle() async throws {
    success(format: .vcSdJwt)
    fetchVcMetadataForVcSdJwtUseCaseSpy.executeAnyCredentialReturnValue = (nil, vcSdJwtOcaBundleMock)

    let (vcSchema, ocaBundle) = try await useCase.execute(anyCredential: anyCredentialSpy)

    XCTAssertNil(vcSchema)
    XCTAssertEqual(ocaBundle, vcSdJwtOcaBundleMock)
    XCTAssertFalse(jsonSchemaValidatorSpy.validateJsonWithCalled)
  }

  func testExecute_vcSdJwtFailure_throwsError() async throws {
    success(format: .vcSdJwt)
    fetchVcMetadataForVcSdJwtUseCaseSpy.executeAnyCredentialThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(anyCredential: anyCredentialSpy)
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testExecute_jsonSchemaInvalid_throwsError() async throws {
    success(format: .vcSdJwt)
    jsonSchemaValidatorSpy.validateJsonWithReturnValue = false

    do {
      _ = try await useCase.execute(anyCredential: anyCredentialSpy)
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? FetchAnyVerifiableCredentialError, .invalidVcSchema)
    }
  }

  func testExecute_jsonSchemaValidatorFailure_throwsError() async throws {
    success(format: .vcSdJwt)
    jsonSchemaValidatorSpy.validateJsonWithThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(anyCredential: anyCredentialSpy)
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  // MARK: Private

  private var useCase = FetchVcMetadataUseCase()
  private var anyCredentialSpy = AnyCredentialSpy()
  private var fetchVcMetadataForVcSdJwtUseCaseSpy = FetchVcMetadataForCredentialUseCaseProtocolSpy()
  private var jsonSchemaValidatorSpy = JsonSchemaValidatorProtocolSpy()
  private var dispatcherMock: [CredentialFormat: FetchVcMetadataForCredentialUseCaseProtocolSpy]!
  private let vcSdJwtOcaBundleMock = "vcSdJwtOcaBundle".data(using: .utf8)!
  private let vcSdJwtJsonSchemaMock = "vcSdJwtJsonSchema".data(using: .utf8)!
  private let keyMock = "testKey"

  private func registerMocks() {
    anyCredentialSpy = AnyCredentialSpy()
    fetchVcMetadataForVcSdJwtUseCaseSpy = FetchVcMetadataForCredentialUseCaseProtocolSpy()
    let jsonSchemaValidatorSpy = JsonSchemaValidatorProtocolSpy()
    self.jsonSchemaValidatorSpy = jsonSchemaValidatorSpy
    let dispatcherMock: [CredentialFormat: FetchVcMetadataForCredentialUseCaseProtocolSpy] = [.vcSdJwt: fetchVcMetadataForVcSdJwtUseCaseSpy]
    self.dispatcherMock = dispatcherMock

    Container.shared.fetchVcMetadataForAnyCredentialDispatcher.register { dispatcherMock }
    Container.shared.jsonSchemaValidator.register { jsonSchemaValidatorSpy }
  }

  private func success(format: CredentialFormat) {
    switch format {
    case .vcSdJwt:
      anyCredentialSpy.format = .vcSdJwt
      anyCredentialSpy.raw = "vcSdJwtPayload"
    case .dcSdJwt:
      anyCredentialSpy.format = .dcSdJwt
      anyCredentialSpy.raw = "dcSdJwtPayload"
    }
    anyCredentialSpy.getClaimsJSONReturnValue = [keyMock: "testValue"]
    fetchVcMetadataForVcSdJwtUseCaseSpy.executeAnyCredentialReturnValue = (vcSdJwtJsonSchemaMock, vcSdJwtOcaBundleMock)
    jsonSchemaValidatorSpy.validateJsonWithReturnValue = true
  }
}

// swiftlint:enable implicitly_unwrapped_optional force_unwrapping
