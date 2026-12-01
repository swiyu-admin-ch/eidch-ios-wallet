import BITCore
import BITQRCode
import FactoryKit
import Foundation
import Spyable

// MARK: - FetchWalletPairingOfferUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol FetchWalletPairingOfferUseCaseProtocol: Sendable {
  func execute(for caseId: String) async throws -> WalletPairingOffer
}

// MARK: - FetchWalletPairingOfferUseCase

struct FetchWalletPairingOfferUseCase: FetchWalletPairingOfferUseCaseProtocol {

  func execute(for caseId: String) async throws -> WalletPairingOffer {
    let pairingResponse = try await sidRepository.pairWallet(caseId: caseId)

    guard let qrCodeImageData = qrCodeGenerator.generate(from: pairingResponse.credentialOfferLink.absoluteString) else {
      throw FetchWalletPairingOfferUseCaseError.QRCodeGenerationFailed
    }

    return WalletPairingOffer(pairingId: pairingResponse.walletPairingId, credentialOfferLink: pairingResponse.credentialOfferLink, qrCodeImageData: qrCodeImageData)
  }

  @Injected(\.qrCodeGenerator) private var qrCodeGenerator
  @Injected(\.sidRepository) private var sidRepository
}

// MARK: - FetchWalletPairingOfferUseCaseError

enum FetchWalletPairingOfferUseCaseError: String, AppError {
  case QRCodeGenerationFailed = "FW000"

  var failureReason: String? {
    switch self {
    case .QRCodeGenerationFailed: "Failed to generate QR code for wallet pairing"
    }
  }
}
