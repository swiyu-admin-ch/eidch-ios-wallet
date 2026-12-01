// swiftlint:disable force_unwrapping
import XCTest
@testable import BITAnyCredentialFormat
@testable import BITCredential
@testable import BITCredentialShared

final class SelectCredentialBundleItemUseCaseTests: XCTestCase {

  // MARK: Internal

  func testCallAsFunction_containsUnpresentedItem_returnsFirstUnpresentedItem() throws {
    let firstPresentedItem = BundleItem(payload: Data("first".utf8), presented: true)
    let firstUnpresentedItem = BundleItem(payload: Data("second".utf8), presented: false)
    let secondUnpresentedItem = BundleItem(payload: Data("third".utf8), presented: false)
    let credential = VerifiableCredential(
      bundleItems: [firstPresentedItem, firstUnpresentedItem, secondUnpresentedItem],
      nextPresentableBundleItemId: firstUnpresentedItem.id,
      format: .vcSdJwt,
      issuerUrl: issuerUrl,
      issuer: "issuer",
      authentication: CredentialAuthentication(accessToken: "accessToken"))

    let result = try useCase(credential)

    XCTAssertEqual(result, firstUnpresentedItem)
  }

  func testCallAsFunction_allItemsPresented_returnsFirstItem() throws {
    let firstPresentedItem = BundleItem(payload: Data("first".utf8), presented: true)
    let secondPresentedItem = BundleItem(payload: Data("second".utf8), presented: true)
    let credential = VerifiableCredential(
      bundleItems: [firstPresentedItem, secondPresentedItem],
      nextPresentableBundleItemId: firstPresentedItem.id,
      format: .vcSdJwt,
      issuerUrl: issuerUrl,
      issuer: "issuer",
      authentication: CredentialAuthentication(accessToken: "accessToken"))

    let result = try useCase(credential)

    XCTAssertEqual(result, firstPresentedItem)
  }

  func testCallAsFunction_noItems_throwsNoBundleItem() {
    let credential = VerifiableCredential(
      bundleItems: [],
      nextPresentableBundleItemId: UUID(),
      format: .vcSdJwt,
      issuerUrl: issuerUrl,
      issuer: "issuer",
      authentication: CredentialAuthentication(accessToken: "accessToken"))

    XCTAssertThrowsError(try useCase(credential)) { error in
      XCTAssertEqual(error as? SelectCredentialBundleItemUseCaseError, .noBundleItem)
    }
  }

  // MARK: Private

  private let issuerUrl = URL(string: "https://issuer.domain.ch")!

  private let useCase: SelectCredentialBundleItemUseCaseProtocol = SelectCredentialBundleItemUseCase()
}
