import BITCore

// swiftlint:disable:next no_l10n_in_domain
import BITL10n
import BITLocalAuthentication
import FactoryKit
import Foundation
import LocalAuthentication
import Spyable

// MARK: - ChangeBiometricStatusUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ChangeBiometricStatusUseCaseProtocol: Sendable {
  func callAsFunction(with uniquePassphrase: Data) async throws
}

// MARK: - ChangeBiometricStatusError

enum ChangeBiometricStatusError: String, AppError {
  case userCancel = "CB400"

  var failureReason: String? {
    switch self {
    case .userCancel: "User cancelled biometric dialog"
    }
  }
}

// MARK: - ChangeBiometricStatusUseCase

struct ChangeBiometricStatusUseCase: ChangeBiometricStatusUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(with uniquePassphrase: Data) async throws {
    let state = getBiometricStateUseCase()

    if state == .enabled {
      try disableBiometricUseCase()
    } else {
      try await enableBiometrics(uniquePassphrase: uniquePassphrase)
    }
  }

  // MARK: Private

  @Injected(\.userSession) private var userSession: Session
  @Injected(\.uniquePassphraseManager) private var uniquePassphraseManager: UniquePassphraseManagerProtocol
  @Injected(\.requestBiometricAuthUseCase) private var requestBiometricAuthUseCase: RequestBiometricAuthUseCaseProtocol
  @Injected(\.updateBiometricUsageUseCase) private var updateBiometricUsageUseCase: UpdateBiometricUsageUseCaseProtocol
  @Injected(\.disableBiometricUseCase) private var disableBiometricUseCase: DisableBiometricUseCaseProtocol
  @Injected(\.getBiometricStateUseCase) private var getBiometricStateUseCase: GetBiometricStateUseCaseProtocol

  private func enableBiometrics(uniquePassphrase: Data) async throws {
    guard userSession.isLoggedIn, let context = userSession.context else {
      throw UserSessionError.notLoggedIn
    }

    do {
      try await requestBiometricAuthUseCase(reason: L10n.biometricSetupReason, context: context)
    } catch LAError.userCancel {
      throw ChangeBiometricStatusError.userCancel
    }

    try uniquePassphraseManager.save(uniquePassphrase: uniquePassphrase, for: .biometric, context: context)
    updateBiometricUsageUseCase(.enabled)
  }
}
