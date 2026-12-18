// swiftlint:disable implicitly_unwrapped_optional
import FactoryKit
import Foundation
import NavigatorUI
import XCTest
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITInvitation
@testable import BITNavigation
@testable import BITNonCompliance
@testable import BITTestingCore
@testable import BITTheming

@MainActor
final class CredentialOfferViewModelTests: XCTestCase {

  // MARK: Internal

  override func setUp() async throws {
    try await super.setUp()
    registerMocks()
  }

  override func tearDown() async throws {
    Container.shared.reset()
    try await super.tearDown()
  }

  func testInit() {
    viewModel = CredentialOfferViewModel(credential: mockCredential)

    XCTAssertEqual(viewModel.credential, mockCredential)
    XCTAssertEqual(viewModel.state, .loading)
    XCTAssertNil(viewModel.actorCompliance)
    XCTAssertNil(viewModel.alert)
    XCTAssertNil(viewModel.credentialViewModel)
  }

  func testOnAppear_withActorCompliance_stateIsResult() async {
    await viewModel.onAppear()

    XCTAssertEqual(viewModel.state, .result)
    XCTAssertFalse(checkIdentityTrustAndActorComplianceUseCase.callAsFunctionForCalled)
  }

  func testOnAppear_withoutActorCompliance_fetchActorCompliance() async {
    viewModel = CredentialOfferViewModel(credential: mockCredential)

    await viewModel.onAppear()

    XCTAssertEqual(viewModel.state, .result)
    XCTAssertEqual(viewModel.actorCompliance, mockActorCompliance)
    XCTAssertEqual(checkIdentityTrustAndActorComplianceUseCase.callAsFunctionForCallsCount, 1)
    XCTAssertEqual(checkIdentityTrustAndActorComplianceUseCase.callAsFunctionForReceivedCredential, mockCredential)
  }

  func testOnAppear_credentialWithoutClaims_rendersClaims() async {
    var cardOnlyCredential = mockCredential
    cardOnlyCredential.clusters = []
    viewModel = CredentialOfferViewModel(credential: cardOnlyCredential)

    await viewModel.onAppear()

    XCTAssertEqual(getCredentialDetailUseCase.callAsFunctionIdReceivedId, cardOnlyCredential.id)
    XCTAssertEqual(viewModel.credential.clusters, mockCredential.clusters)
    XCTAssertEqual(viewModel.state, .result)
  }

  func testOnAppear_loadingClaimsFails_navigatesToError() async {
    var cardOnlyCredential = mockCredential
    cardOnlyCredential.clusters = []
    getCredentialDetailUseCase.callAsFunctionIdThrowableError = TestingError.error
    viewModel = CredentialOfferViewModel(credential: cardOnlyCredential)

    await viewModel.onAppear()

    guard case .offerError = viewModel.destination else {
      return XCTFail("Expected offerError destination")
    }
  }

  func testOnAppear_credentialWithClaims_doesNotLoadAgain() async {
    await viewModel.onAppear()

    XCTAssertFalse(getCredentialDetailUseCase.callAsFunctionIdCalled)
    XCTAssertEqual(viewModel.credential, mockCredential)
  }

  func testOnAppear_fetchTrustInformationFails_navigatesToError() async {
    checkIdentityTrustAndActorComplianceUseCase.callAsFunctionForThrowableError = TestingError.error

    viewModel = CredentialOfferViewModel(credential: mockCredential)

    await viewModel.onAppear()

    XCTAssertNil(viewModel.actorCompliance)
    guard case .offerError(let errorDataset, _, _) = viewModel.destination else {
      return XCTFail("Expected error destination")
    }
    XCTAssertEqual(errorDataset.error as? TestingError, .error)
  }

  func testUpdateCredentialViewModel_light_argumentsPassed() {
    viewModel.updateCredentialViewModel(with: themeMock)

    XCTAssertEqual(viewModel.credential.displays, mockCredential.displays)
  }

  func testConfirmAccept() async {
    viewModel.state = .result

    await viewModel.confirmAccept()

    XCTAssertEqual(acceptCredentialUseCase.callAsFunctionComplianceStatementReceivedArguments?.credential, mockCredential)
    XCTAssertEqual(acceptCredentialUseCase.callAsFunctionComplianceStatementReceivedArguments?.complianceStatement, mockStatement)
    XCTAssertEqual(acceptCredentialUseCase.callAsFunctionComplianceStatementCallsCount, 1)
    XCTAssertEqual(viewModel.state, .result)
    XCTAssertTrue(viewModel.isOfferAccepted)
  }

  func testConfirmAccept_acceptCredentialFails_navigatesToError() async {
    acceptCredentialUseCase.callAsFunctionComplianceStatementThrowableError = TestingError.error

    await viewModel.confirmAccept()

    guard case .offerError(let errorDataset, _, _) = viewModel.destination else {
      return XCTFail("Expected error destination")
    }
    XCTAssertEqual(errorDataset.error as? TestingError, .error)
  }

  func testConfirmDecline() async {
    await viewModel.confirmDecline()

    XCTAssertEqual(deleteCredentialUseCase.executeReceivedCredential?.id, mockCredential.id)
    XCTAssertEqual(deleteCredentialUseCase.executeCallsCount, 1)
    XCTAssertTrue(viewModel.isOfferDeclined)
  }

  func testConfirmDecline_deleteCredentialFails_navigatesToError() async {
    deleteCredentialUseCase.executeThrowableError = TestingError.error

    await viewModel.confirmDecline()

    guard case .offerError(let errorDataset, _, _) = viewModel.destination else {
      return XCTFail("Expected error destination")
    }
    XCTAssertEqual(errorDataset.error as? TestingError, .error)
  }

  func testConfirmDeclineAndReportIssuer_deletesTheCredentialThenRoutesToTheReport() async {
    await viewModel.confirmDeclineAndReportIssuer()

    XCTAssertEqual(deleteCredentialUseCase.executeReceivedCredential?.id, mockCredential.id)
    XCTAssertFalse(viewModel.isOfferDeclined)

    guard case .external(.declinedOfferReport(let evidence, let actor)) = viewModel.destination else {
      return XCTFail("Expected the declined offer report destination, got \(String(describing: viewModel.destination))")
    }
    XCTAssertEqual(evidence.issuerDid, mockCredential.issuer)
    XCTAssertEqual(evidence.issuerUrl, mockCredential.issuerUrl.absoluteString)
    XCTAssertEqual(evidence.createdAt, mockCredential.createdAt)
    XCTAssertEqual(actor?.name, mockCredential.issuerDisplays.findActorDisplayWithFallback()?.name)
  }

  func testConfirmDeclineAndReportIssuer_capturesTheCredentialItselfForIllegalContentReports() async {
    await viewModel.confirmDeclineAndReportIssuer()

    guard case .external(.declinedOfferReport(let evidence, _)) = viewModel.destination else {
      return XCTFail("Expected the declined offer report destination")
    }
    XCTAssertEqual(evidence.issuedCredential, mockCredential.bundleItems.first.map { String(decoding: $0.payload, as: UTF8.self) })
  }

  func testConfirmDeclineAndReportIssuer_capturesTheIssuanceMedia() async {
    var credential = mockCredential
    credential.media = [
      CredentialMedia(kind: .issuerMetadata, mimeType: MimeType.jwt.rawValue, data: Data("metadata-jws".utf8)),
      CredentialMedia(kind: .ocaBundle, mimeType: MimeType.json.rawValue, data: Data("oca-bundle".utf8)),
    ]
    viewModel = CredentialOfferViewModel(credential: credential)

    await viewModel.confirmDeclineAndReportIssuer()

    guard case .external(.declinedOfferReport(let evidence, _)) = viewModel.destination else {
      return XCTFail("Expected the declined offer report destination")
    }
    XCTAssertEqual(evidence.signedMetadataJwt, "metadata-jws")
    XCTAssertEqual(evidence.ocaBundle, "oca-bundle")
  }

  func testConfirmDeclineAndReportIssuer_deleteCredentialFails_navigatesToError() async {
    deleteCredentialUseCase.executeThrowableError = TestingError.error

    await viewModel.confirmDeclineAndReportIssuer()

    guard case .offerError(let errorDataset, _, _) = viewModel.destination else {
      return XCTFail("Expected error destination")
    }
    XCTAssertEqual(errorDataset.error as? TestingError, .error)
  }

  func testIsIssuerReportAllowed_followsTheNonComplianceReportFlag() {
    Container.shared.isNonComplianceReportEnabled.register { false }
    XCTAssertFalse(CredentialOfferViewModel(credential: mockCredential).isIssuerReportAllowed)

    Container.shared.isNonComplianceReportEnabled.register { true }
    XCTAssertTrue(CredentialOfferViewModel(credential: mockCredential).isIssuerReportAllowed)
  }

  func testAccept() async {
    viewModel.actorComplianceResult = ActorComplianceResult(compliance: .compliant, statement: mockStatement)
    viewModel.state = .result

    await viewModel.accept()

    XCTAssertEqual(acceptCredentialUseCase.callAsFunctionComplianceStatementReceivedArguments?.credential, mockCredential)
    XCTAssertEqual(acceptCredentialUseCase.callAsFunctionComplianceStatementReceivedArguments?.complianceStatement, mockStatement)
    XCTAssertEqual(acceptCredentialUseCase.callAsFunctionComplianceStatementCallsCount, 1)
    XCTAssertEqual(viewModel.state, .result)
  }

  func testAccept_nonCompliantActor_showsAlert() async {
    await viewModel.accept()

    XCTAssertEqual(viewModel.alert, .nonCompliantActor)
    XCTAssertFalse(acceptCredentialUseCase.callAsFunctionComplianceStatementCalled)
  }

  func testAccept_nonCompliantActorWithForce_accepts() async {
    viewModel.state = .result

    await viewModel.accept(force: true)

    XCTAssertNil(viewModel.alert)
    XCTAssertEqual(acceptCredentialUseCase.callAsFunctionComplianceStatementReceivedArguments?.credential, mockCredential)
    XCTAssertEqual(acceptCredentialUseCase.callAsFunctionComplianceStatementReceivedArguments?.complianceStatement, mockStatement)
    XCTAssertEqual(acceptCredentialUseCase.callAsFunctionComplianceStatementCallsCount, 1)
    XCTAssertEqual(viewModel.state, .result)
  }

  func testDecline_success() {
    viewModel.decline()

    XCTAssertEqual(viewModel.state, .decline)
  }

  func testCancelDecline_success() {
    viewModel.cancelDecline()

    XCTAssertEqual(viewModel.state, .result)
  }

  // MARK: Private

  private lazy var viewModel: CredentialOfferViewModel = {
    let viewModel = CredentialOfferViewModel(credential: mockCredential)
    viewModel.actorComplianceResult = mockActorComplianceResult
    return viewModel
  }()

  private let mockCredential = VerifiableCredential.Mock.sample
  private let mockActorCompliance = ActorCompliance.notCompliant(LocalizedDisplay(values: ["en": "reason EN"]))
  private let mockStatement = Data("statement".utf8)
  private lazy var mockActorComplianceResult = ActorComplianceResult(compliance: mockActorCompliance, statement: mockStatement)
  private let themeMock = "light"

  private var acceptCredentialUseCase: AcceptCredentialUseCaseProtocolSpy!
  private var deleteCredentialUseCase: DeleteCredentialUseCaseProtocolSpy!
  private var checkIdentityTrustAndActorComplianceUseCase: CheckIdentityTrustAndActorComplianceUseCaseProtocolSpy!
  private var getCredentialDetailUseCase: GetCredentialDetailUseCaseProtocolSpy!

  private func registerMocks() {
    let deleteCredentialUseCase = DeleteCredentialUseCaseProtocolSpy()
    self.deleteCredentialUseCase = deleteCredentialUseCase
    let acceptCredentialUseCase = AcceptCredentialUseCaseProtocolSpy()
    self.acceptCredentialUseCase = acceptCredentialUseCase
    acceptCredentialUseCase.callAsFunctionComplianceStatementReturnValue = mockCredential
    let checkIdentityTrustAndActorComplianceUseCase = CheckIdentityTrustAndActorComplianceUseCaseProtocolSpy()
    self.checkIdentityTrustAndActorComplianceUseCase = checkIdentityTrustAndActorComplianceUseCase
    checkIdentityTrustAndActorComplianceUseCase.callAsFunctionForReturnValue = mockActorComplianceResult
    let getCredentialDetailUseCase = GetCredentialDetailUseCaseProtocolSpy()
    self.getCredentialDetailUseCase = getCredentialDetailUseCase
    getCredentialDetailUseCase.callAsFunctionIdReturnValue = mockCredential

    Container.shared.deleteCredentialUseCase.register { deleteCredentialUseCase }
    Container.shared.acceptCredentialUseCase.register { acceptCredentialUseCase }
    Container.shared.checkIdentityTrustAndActorComplianceUseCase.register { checkIdentityTrustAndActorComplianceUseCase }
    Container.shared.getCredentialDetailUseCase.register { getCredentialDetailUseCase }
    Container.shared.preferredUserLanguageCodes.register { ["de"] }
  }

}
