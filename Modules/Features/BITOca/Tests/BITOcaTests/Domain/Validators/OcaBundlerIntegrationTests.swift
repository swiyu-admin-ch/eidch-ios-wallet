import FactoryKit
import Spyable
import XCTest
@testable import BITCore
@testable import BITOca

// MARK: - OcaBundleValidatorTests

final class OcaBundlerIntegrationTests: XCTestCase {

  func testCreateOcaBundle_validSimple_createsValid() throws {
    let ocaBundle = try OcaBundler().createOcaBundle(OcaBundle.Mock.simpleSampleData)
    XCTAssertEqual(ocaBundle.captureBases.count, 1)
    XCTAssertEqual(ocaBundle.overlays.count, 13)
  }

  func testCreateOcaBundle_validElfa_createsValid() throws {
    let ocaBundle = try OcaBundler().createOcaBundle(OcaBundle.Mock.elfaData)
    XCTAssertEqual(ocaBundle.captureBases.count, 2)
    XCTAssertEqual(ocaBundle.overlays.count, 25)
  }

  func testCreateOcaBundle_nested_createsValid() throws {
    let ocaBundle = try OcaBundler().createOcaBundle(OcaBundle.Mock.nestedData)
    XCTAssertEqual(ocaBundle.captureBases.count, 4)
    XCTAssertEqual(ocaBundle.overlays.count, 20)
  }

  func testCreateOcaBundle_chasseral_createsValid() throws {
    let ocaBundle = try OcaBundler().createOcaBundle(OcaBundle.Mock.chasseralData)
    XCTAssertEqual(ocaBundle.captureBases.count, 5)
    XCTAssertEqual(ocaBundle.overlays.count, 58)
  }
}
