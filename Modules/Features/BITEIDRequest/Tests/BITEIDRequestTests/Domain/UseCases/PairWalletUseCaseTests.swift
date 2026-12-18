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
    XCTAssertEqual(credentialRepository.createDeferredCredentialLinkedToEIDRequestCaseWithIdCallsCount, 1)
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

    XCTAssertEqual(credentialRepository.createDeferredCredentialLinkedToEIDRequestCaseWithIdReceivedArguments?.deferredCredential, mockDeferredCredential)
    XCTAssertEqual(credentialRepository.createDeferredCredentialLinkedToEIDRequestCaseWithIdReceivedArguments?.caseId, caseId)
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

  func testExecute_createCredentialThrowsError_throwsError() async throws {
    credentialRepository.createDeferredCredentialLinkedToEIDRequestCaseWithIdThrowableError = TestingError.error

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

  private var useCase: PairWalletUseCase!

  private var sidRepository: SIDRepositoryProtocolSpy!
  private var fetchCredentialUseCase: FetchCredentialUseCaseProtocolSpy!
  private var credentialRepository: CredentialRepositoryProtocolSpy!
  private var credentialOfferInvitationUrlValidator: CredentialOfferInvitationUrlValidatorProtocolSpy!
  private var createCredentialOfferUseCase: CreateCredentialOfferUseCaseProtocolSpy!

  private func registerMocks() {
    let sidRepository = SIDRepositoryProtocolSpy()
    self.sidRepository = sidRepository
    let fetchCredentialUseCase = FetchCredentialUseCaseProtocolSpy()
    self.fetchCredentialUseCase = fetchCredentialUseCase
    let credentialRepository = CredentialRepositoryProtocolSpy()
    self.credentialRepository = credentialRepository
    let credentialOfferInvitationUrlValidator = CredentialOfferInvitationUrlValidatorProtocolSpy()
    self.credentialOfferInvitationUrlValidator = credentialOfferInvitationUrlValidator
    let createCredentialOfferUseCase = CreateCredentialOfferUseCaseProtocolSpy()
    self.createCredentialOfferUseCase = createCredentialOfferUseCase

    Container.shared.sidRepository.register { sidRepository }
    Container.shared.fetchCredentialUseCase.register { fetchCredentialUseCase }
    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.credentialOfferInvitationUrlValidator.register { credentialOfferInvitationUrlValidator }
    Container.shared.createCredentialOfferUseCase.register { createCredentialOfferUseCase }
  }

  private func createSuccessState() {
    sidRepository.pairWalletCaseIdReturnValue = mockWalletPairingResponse
    createCredentialOfferUseCase.callAsFunctionUrlReturnValue = mockCredentialOffer
    fetchCredentialUseCase.callAsFunctionFromReturnValue = mockDeferredCredential
  }

}

// swiftlint:enable implicitly_unwrapped_optional force_unwrapping force_try
