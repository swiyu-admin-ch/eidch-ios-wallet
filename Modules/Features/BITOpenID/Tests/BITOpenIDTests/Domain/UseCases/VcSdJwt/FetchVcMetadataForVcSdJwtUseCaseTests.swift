// swiftlint:disable implicitly_unwrapped_optional force_unwrapping
import FactoryKit
import XCTest
@testable import BITAnyCredentialFormat
@testable import BITJWT
@testable import BITOca
@testable import BITOpenID
@testable import BITSdJWT
@testable import BITTestingCore

// MARK: - FetchVcMetadataForVcSdJwtUseCaseTests

final class FetchVcMetadataForVcSdJwtUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()
    Container.shared.reset()
    registerMocks()
    useCase = FetchVcMetadataForVcSdJwtUseCase()
    success()
  }

  func testExecute_vcSdJwt_returnsVcSchemaAndOcaBundle() async throws {
    let (vcSchema, ocaBundle) = try await useCase.execute(anyCredential: vcSdJWSMock)

    XCTAssertEqual(vcSchema, vcSchemaMock)
    XCTAssertEqual(ocaBundle, ocaBundleMock)
  }

  func testExecute_vcSdJwt_argumentsPassed() async throws {
    _ = try await useCase.execute(anyCredential: vcSdJWSMock)

    XCTAssertEqual(typeMetadataServiceSpy.fetchFromVctReceivedArguments?.vct, vcSdJWSMock.payload.vct)
    XCTAssertEqual(typeMetadataServiceSpy.fetchFromVctReceivedArguments?.uri.url.absoluteString, vcSdJWSMock.payload.vct)
    XCTAssertEqual(typeMetadataServiceSpy.fetchFromVctReceivedArguments?.uri.integrity, vcSdJWSMock.payload.vctIntegrity)
    XCTAssertEqual(vcSchemaServiceSpy.fetchForReceivedTypeMetadata, typeMetadataMock)
    XCTAssertEqual(ocaBundleServiceSpy.fetchVcSdJwtOcaBundleFromReceivedOcaRendering, typeMetadataMock.displays?.first?.rendering?.oca)
  }

  func testExecute_vcSdJwtMetadata_returnsVcSchemaAndOcaBundle() async throws {
    let (vcSchema, ocaBundle) = try await useCase.execute(metadata: vcSdJwtMetadataMock)

    XCTAssertEqual(vcSchema, vcSchemaMock)
    XCTAssertEqual(ocaBundle, ocaBundleMock)
  }

  func testExecute_vcSdJwtMetadata_argumentsPassed() async throws {
    _ = try await useCase.execute(metadata: vcSdJwtMetadataMock)

    XCTAssertEqual(typeMetadataServiceSpy.fetchFromVctReceivedArguments?.vct, Self.vctMock)
    XCTAssertEqual(typeMetadataServiceSpy.fetchFromVctReceivedArguments?.uri.url.absoluteString, Self.vctMock)
    XCTAssertEqual(typeMetadataServiceSpy.fetchFromVctReceivedArguments?.uri.integrity, Self.vctIntegrityMock)
    XCTAssertEqual(vcSchemaServiceSpy.fetchForReceivedTypeMetadata, typeMetadataMock)
    XCTAssertEqual(ocaBundleServiceSpy.fetchVcSdJwtOcaBundleFromReceivedOcaRendering, typeMetadataMock.displays?.first?.rendering?.oca)
  }

  func testExecute_notVcSdJwt_throwsError() async throws {
    do {
      _ = try await useCase.execute(anyCredential: MockAnyCredential())
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? CredentialFormatError, .formatNotSupported)
    }
  }

  func testExecute_notVcSdJwtMetadata_throwsError() async throws {
    do {
      _ = try await useCase.execute(metadata: MockAnyCredentialConfigurationSupported())
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? CredentialFormatError, .formatNotSupported)
    }
  }

  func testExecute_vcSchemaFetchReturnsNil_returnsNilVcSchemaAndOcaBundle() async throws {
    vcSchemaServiceSpy.fetchForReturnValue = nil

    let (vcSchema, ocaBundle) = try await useCase.execute(anyCredential: vcSdJWSMock)

    XCTAssertNil(vcSchema)
    XCTAssertEqual(ocaBundle, ocaBundleMock)
  }

  func testExecute_typeMetadataFailure_throwsError() async throws {
    typeMetadataServiceSpy.fetchFromVctThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(anyCredential: vcSdJWSMock)
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testExecute_typeMetadataIsNil_returnsNilVcSchemaAndNilOcaBundle() async throws {
    typeMetadataServiceSpy.fetchFromVctReturnValue = nil

    let (vcSchema, ocaBundle) = try await useCase.execute(anyCredential: vcSdJWSMock)

    XCTAssertNil(vcSchema)
    XCTAssertNil(ocaBundle)
  }

  func testExecute_nonURLVctWithoutVctIntegrity_returnsNilVcSchemaAndNilOcaBundle() async throws {
    let vcSdJWSMock = createVcSdJWS(vct: Self.nonURLVctMock)

    let (vcSchema, ocaBundle) = try await useCase.execute(anyCredential: vcSdJWSMock)

    XCTAssertNil(vcSchema)
    XCTAssertNil(ocaBundle)
    XCTAssertFalse(typeMetadataServiceSpy.fetchFromVctCalled)
  }

  func testExecute_invalidVctWithVctIntegrity_throwsError() async throws {
    let vcSdJWSMock = createVcSdJWS(vct: Self.nonURLVctMock, vctIntegrity: Self.vctIntegrityMock)
    let useCase = useCase

    await XCTAssertThrowsErrorAsync(try await useCase.execute(anyCredential: vcSdJWSMock)) { error in
      XCTAssertEqual(error as? VcMetadataForVcSdJwtError, .superfluousVctIntegrity)
    }

    XCTAssertFalse(typeMetadataServiceSpy.fetchFromVctCalled)
  }

  func testExecute_vcSchemaFetchFailure_throwsError() async throws {
    vcSchemaServiceSpy.fetchForThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(anyCredential: vcSdJWSMock)
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testExecute_fetchOcaBundleFailure_throwsError() async throws {
    ocaBundleServiceSpy.fetchVcSdJwtOcaBundleFromThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(anyCredential: vcSdJWSMock)
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testExecute_vcSchemaValidationThrows_throwsError() async throws {
    vcSdJwtSchemaValidatorSpy.validateSchemaThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(anyCredential: vcSdJWSMock)
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testExecute_vcSchemaValidationFails_throwsError() async throws {
    vcSdJwtSchemaValidatorSpy.validateSchemaReturnValue = false

    do {
      _ = try await useCase.execute(anyCredential: vcSdJWSMock)
      XCTFail("An error was expected")
    } catch {
      XCTAssertEqual(error as? FetchAnyVerifiableCredentialError, .invalidVcSchema)
    }
  }

  // MARK: Private

  private static let vctMock = "https://vct.example.com"
  private static let nonURLVctMock = "vct"
  private static let vctIntegrityMock = "vctIntegrity"

  private let vcSdJWSMock = VcSdJWS.Mock.sample
  private let vcSdJwtMetadataMock = CredentialIssuerMetadata.VcSdJwtCredentialConfigurationSupported(format: .vcSdJwt, vct: vctMock, vctIntegrity: vctIntegrityMock)
  private let ocaBundleMock = "rawOcaBundle".data(using: .utf8)!
  private let vcSchemaMock = "vcSchema".data(using: .utf8)!
  private let typeMetadataMock = TypeMetadata.Mock.sample

  private var vcSchemaServiceSpy = VcSchemaServiceProtocolSpy()
  private var vcSdJwtSchemaValidatorSpy = VcSdJwtSchemaValidatorProtocolSpy()
  private var typeMetadataServiceSpy = TypeMetadataServiceProtocolSpy()
  private var ocaBundleServiceSpy = OCABundleServiceProtocolSpy()

  private var useCase = FetchVcMetadataForVcSdJwtUseCase()

  private func registerMocks() {
    let vcSchemaServiceSpy = VcSchemaServiceProtocolSpy()
    self.vcSchemaServiceSpy = vcSchemaServiceSpy
    let vcSdJwtSchemaValidatorSpy = VcSdJwtSchemaValidatorProtocolSpy()
    self.vcSdJwtSchemaValidatorSpy = vcSdJwtSchemaValidatorSpy
    let typeMetadataServiceSpy = TypeMetadataServiceProtocolSpy()
    self.typeMetadataServiceSpy = typeMetadataServiceSpy
    let ocaBundleServiceSpy = OCABundleServiceProtocolSpy()
    self.ocaBundleServiceSpy = ocaBundleServiceSpy

    Container.shared.vcSchemaService.register { vcSchemaServiceSpy }
    Container.shared.vcSdJwtSchemaValidator.register { vcSdJwtSchemaValidatorSpy }
    Container.shared.typeMetadataService.register { typeMetadataServiceSpy }
    Container.shared.ocaBundleService.register { ocaBundleServiceSpy }
  }

  private func success() {
    vcSchemaServiceSpy.fetchForReturnValue = vcSchemaMock
    vcSdJwtSchemaValidatorSpy.validateSchemaReturnValue = true
    typeMetadataServiceSpy.fetchFromVctReturnValue = typeMetadataMock
    ocaBundleServiceSpy.fetchVcSdJwtOcaBundleFromReturnValue = ocaBundleMock
  }

  private func createVcSdJWS(vct: String, vctIntegrity: String? = nil) -> VcSdJWS {
    let jwt = VcSdJwt(vct: vct, vctIntegrity: vctIntegrity)
    let jws = JWS(payload: jwt, rawPayload: String(), rawJWS: String(), header: JWSHeader(algorithm: .ES256))
    return VcSdJWS(
      jws: jws,
      payload: jwt,
      resolvedJSON: [:],
      rawSdJWS: String(),
      disclosures: [],
      rawKeyBinding: nil,
      keyIdentifierDid: "did:tdw:example")
  }
}
