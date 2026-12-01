import BITCore
import FactoryKit
import Foundation
import Spyable

// MARK: - CompareWalletPairingUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol CompareWalletPairingUseCaseProtocol: Sendable {
  func callAsFunction(for caseId: String) async throws
}

// MARK: - CompareWalletPairingUseCase

struct CompareWalletPairingUseCase: CompareWalletPairingUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(for caseId: String) async throws {
    let status = try await sidRepository.fetchRequestStatus(for: caseId)

    guard
      let pairedWallets = status.targetWallets?.pairedWallets,
      !pairedWallets.isEmpty
    else {
      throw CompareWalletPairingUseCaseError.noDevicePaired
    }

    let savedPairingIds = try await eIDRequestCaseRepository.getPairingIds(forRequestCaseId: caseId)

    let remotePairingIds = Set(pairedWallets.map(\.walletPairingId))
    let localPairingIds = Set(savedPairingIds)

    guard remotePairingIds.isSubset(of: localPairingIds) else {
      throw CompareWalletPairingUseCaseError.invalidPairingCount
    }
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.sidRepository) private var sidRepository: SIDRepositoryProtocol
  @ObservationIgnored @Injected(\.eIDRequestCaseRepository) private var eIDRequestCaseRepository: EIDRequestCaseRepositoryProtocol
}

// MARK: - CompareWalletPairingUseCaseError

enum CompareWalletPairingUseCaseError: String, AppError {
  case invalidPairingCount = "WP000"
  case noDevicePaired = "WP001"

  var failureReason: String? {
    switch self {
    case .invalidPairingCount: "Local pairing id count does not match remote"
    case .noDevicePaired: "No device with a paired wallet found"
    }
  }
}
