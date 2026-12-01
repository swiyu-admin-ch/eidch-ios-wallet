import BITCore
import BITCredential
import BITCredentialShared
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - PairWalletUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol PairWalletUseCaseProtocol: Sendable {
  @discardableResult
  func execute(for caseId: String) async throws -> String
}

// MARK: - PairWalletUseCase

struct PairWalletUseCase: PairWalletUseCaseProtocol {

  // MARK: Internal

  func execute(for caseId: String) async throws -> String {
    let walletPairingResponse = try await sidRepository.pairWallet(caseId: caseId)
    try credentialOfferInvitationUrlValidator.validate(walletPairingResponse.credentialOfferLink)
    let credentialOffer = try createCredentialOfferUseCase(url: walletPairingResponse.credentialOfferLink)
    let credential = try await fetchCredentialUseCase(from: credentialOffer)

    guard let deferredCredential = credential as? DeferredCredential else {
      throw PairWalletUseCaseError.invalidCredential // Expect only a deferred credential here
    }

    var eIDRequestCase = try await eIDRequestCaseRepository.get(id: caseId)
    eIDRequestCase.deferredCredential = deferredCredential

    try await eIDRequestCaseRepository.update(eIDRequestCase)

    return walletPairingResponse.walletPairingId
  }

  // MARK: Private

  @Injected(\.sidRepository) private var sidRepository: SIDRepositoryProtocol
  @Injected(\.fetchCredentialUseCase) private var fetchCredentialUseCase: FetchCredentialUseCaseProtocol
  @Injected(\.eIDRequestCaseRepository) private var eIDRequestCaseRepository: EIDRequestCaseRepositoryProtocol
  @Injected(\.credentialOfferInvitationUrlValidator) private var credentialOfferInvitationUrlValidator: CredentialOfferInvitationUrlValidatorProtocol
  @Injected(\.createCredentialOfferUseCase) private var createCredentialOfferUseCase: CreateCredentialOfferUseCaseProtocol
}

// MARK: - PairWalletUseCaseError

enum PairWalletUseCaseError: String, AppError {
  case invalidCredential = "PW000"

  var failureReason: String? {
    switch self {
    case .invalidCredential: "Other credential type than deferred received during pairing of wallet"
    }
  }
}
