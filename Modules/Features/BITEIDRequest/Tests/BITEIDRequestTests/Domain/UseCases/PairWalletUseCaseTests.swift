import FactoryKit
import XCTest
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITEIDRequest
@testable import BITEIDRequestShared
@testable import BITOpenID
@testable import BITTestingCore

// swiftlint:disable implicitly_unwrapped_optional force_unwrapping force_try

final class PairWalletUseCaseTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    super.setUp()

    registerMocks()
    useCase = PairWalletUseCase()
    createSuccessState()
  }

  func testExecute_success_assertCount() async throws {
    let result = try await useCase.execute(for: caseId)

    XCTAssertEqual(result, mockWalletPairingResponse.walletPairingId)
    XCTAssertEqual(sidRepository.pairWalletCaseIdCallsCount, 1)
    XCTAssertEqual(credentialOfferInvitationUrlValidator.validateCallsCount, 1)
    XCTAssertEqual(createCredentialOfferUseCase.callAsFunctionUrlCallsCount, 1)
    XCTAssertEqual(fetchCredentialUseCase.callAsFunctionFromCallsCount, 1)
    XCTAssertEqual(eIDRequestCaseRepository.getIdCallsCount, 1)
    XCTAssertEqual(eIDRequestCaseRepository.updateCallsCount, 1)
  }

  func testExecute_success_assertParameters() async throws {
    let validator = try XCTUnwrap(credentialOfferInvitationUrlValidator)
    createCredentialOfferUseCase.callAsFunctionUrlClosure = { [mockCredentialOffer] url in
      XCTAssertEqual(validator.validateReceivedUrl, url)
      return mockCredentialOffer
    }

    _ = try await useCase.execute(for: caseId)

    XCTAssertEqual(sidRepository.pairWalletCaseIdReceivedCaseId, caseId)
    XCTAssertEqual(credentialOfferInvitationUrlValidator.validateReceivedUrl, mockWalletPairingResponse.credentialOfferLink)
    XCTAssertEqual(createCredentialOfferUseCase.callAsFunctionUrlReceivedUrl, mockWalletPairingResponse.credentialOfferLink)
    XCTAssertEqual(fetchCredentialUseCase.callAsFunctionFromReceivedOffer, mockCredentialOffer)

    XCTAssertEqual(eIDRequestCaseRepository.getIdReceivedId, caseId)
    XCTAssertEqual(eIDRequestCaseRepository.updateReceivedEIDRequestCase?.deferredCredential, mockDeferredCredential)

  }

  func testExecute_receiveCredential_throws() async throws {
    fetchCredentialUseCase.callAsFunctionFromReturnValue = VerifiableCredential.Mock.sample

    do {
      _ = try await useCase.execute(for: caseId)
      XCTFail("Expected an error")
    } catch {
      XCTAssertEqual(error as? PairWalletUseCaseError, .invalidCredential)
    }
  }

  func testExecute_pairWalletThrowsError_throwsError() async throws {
    sidRepository.pairWalletCaseIdThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(for: caseId)
      XCTFail("Expected an error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testExecute_validateOfferThrowsError_throwsError() async throws {
    credentialOfferInvitationUrlValidator.validateThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(for: caseId)
      XCTFail("Expected an error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }

    XCTAssertFalse(createCredentialOfferUseCase.callAsFunctionUrlCalled)
    XCTAssertFalse(fetchCredentialUseCase.callAsFunctionFromCalled)
  }

  func testExecute_createOfferThrowsError_throwsError() async throws {
    createCredentialOfferUseCase.callAsFunctionUrlThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(for: caseId)
      XCTFail("Expected an error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }

    XCTAssertTrue(credentialOfferInvitationUrlValidator.validateCalled)
    XCTAssertFalse(fetchCredentialUseCase.callAsFunctionFromCalled)
  }

  func testExecute_fetchCredentialThrowsError_throwsError() async throws {
    fetchCredentialUseCase.callAsFunctionFromThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(for: caseId)
      XCTFail("Expected an error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testExecute_getEidRequestCaseThrowsError_throwsError() async throws {
    eIDRequestCaseRepository.getIdThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(for: caseId)
      XCTFail("Expected an error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  func testExecute_updateRequestCaseThrowsError_throwsError() async throws {
    eIDRequestCaseRepository.updateThrowableError = TestingError.error

    do {
      _ = try await useCase.execute(for: caseId)
      XCTFail("Expected an error")
    } catch {
      XCTAssertEqual(error as? TestingError, .error)
    }
  }

  // MARK: Private

  private let caseId = "caseId"
  private let mockCredentialOffer = CredentialOffer.Mock.sample
  private var mockDeferredCredential = DeferredCredential.Mock.sample
  private let mockWalletPairingResponse = WalletPairingResponse.Mock.sample
  private let mockEIDRequestCase = EIDRequestCase.Mock.sampleAgentReview

  private var useCase: PairWalletUseCase!

  private var sidRepository: SIDRepositoryProtocolSpy!
  private var fetchCredentialUseCase: FetchCredentialUseCaseProtocolSpy!
  private var eIDRequestCaseRepository: EIDRequestCaseRepositoryProtocolSpy!
  private var credentialOfferInvitationUrlValidator: CredentialOfferInvitationUrlValidatorProtocolSpy!
  private var createCredentialOfferUseCase: CreateCredentialOfferUseCaseProtocolSpy!

  private func registerMocks() {
    let sidRepository = SIDRepositoryProtocolSpy()
    self.sidRepository = sidRepository
    let fetchCredentialUseCase = FetchCredentialUseCaseProtocolSpy()
    self.fetchCredentialUseCase = fetchCredentialUseCase
    let eIDRequestCaseRepository = EIDRequestCaseRepositoryProtocolSpy()
    self.eIDRequestCaseRepository = eIDRequestCaseRepository
    let credentialOfferInvitationUrlValidator = CredentialOfferInvitationUrlValidatorProtocolSpy()
    self.credentialOfferInvitationUrlValidator = credentialOfferInvitationUrlValidator
    let createCredentialOfferUseCase = CreateCredentialOfferUseCaseProtocolSpy()
    self.createCredentialOfferUseCase = createCredentialOfferUseCase

    Container.shared.sidRepository.register { sidRepository }
    Container.shared.fetchCredentialUseCase.register { fetchCredentialUseCase }
    Container.shared.eIDRequestCaseRepository.register { eIDRequestCaseRepository }
    Container.shared.credentialOfferInvitationUrlValidator.register { credentialOfferInvitationUrlValidator }
    Container.shared.createCredentialOfferUseCase.register { createCredentialOfferUseCase }
  }

  private func createSuccessState() {
    sidRepository.pairWalletCaseIdReturnValue = mockWalletPairingResponse
    createCredentialOfferUseCase.callAsFunctionUrlReturnValue = mockCredentialOffer
    fetchCredentialUseCase.callAsFunctionFromReturnValue = mockDeferredCredential
    eIDRequestCaseRepository.getIdReturnValue = mockEIDRequestCase
    eIDRequestCaseRepository.updateReturnValue = mockEIDRequestCase
  }

}

// swiftlint:enable implicitly_unwrapped_optional force_unwrapping force_try
