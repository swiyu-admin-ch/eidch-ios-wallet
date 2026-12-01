import BITAnalytics
import BITCore
import BITL10n
import FactoryKit
import SwiftUI

// MARK: - CurrentPinCodeViewModel

@MainActor
@Observable
final class CurrentPinCodeViewModel: ViewModel, Vibrating {

  // MARK: Lifecycle

  init(router: ChangePinCodeInternalRoutes) {
    self.router = router
    super.init()
    evaluateAttempts()
  }

  // MARK: Internal

  override var errorPrefix: String {
    "CUP"
  }

  var attempts = 0
  var pinCode = ""
  var errorMessage: String?

  var isSubmitEnabled: Bool {
    pinCode.trimmingCharacters(in: .whitespacesAndNewlines).count >= pinCodeMinimumSize
  }

  func submit() {
    do {
      let trimmedPinCode = pinCode.trimmingCharacters(in: .whitespacesAndNewlines)
      router.context.uniquePassphrase = try getUniquePassphraseUseCase(from: trimmedPinCode)
      reset()
      router.newPinCode()
    } catch {
      handleError(error)
    }
  }

  func onAppear() {
    evaluateAttempts()
  }

  // MARK: Private

  private let router: ChangePinCodeInternalRoutes

  @ObservationIgnored @Injected(\.getUniquePassphraseUseCase) private var getUniquePassphraseUseCase
  @ObservationIgnored @Injected(\.lockWalletUseCase) private var lockWalletUseCase
  @ObservationIgnored @Injected(\.registerLoginAttemptUseCase) private var registerLoginAttemptUseCase
  @ObservationIgnored @Injected(\.getLoginAttemptCounterUseCase) private var getLoginAttemptCounterUseCase
  @ObservationIgnored @Injected(\.resetLoginAttemptCounterUseCase) private var resetLoginAttemptCounterUseCase
  @ObservationIgnored @Injected(\.analytics) private var analytics
  @ObservationIgnored @Injected(\.attemptsLimit) private var attemptsLimit: Int
  @ObservationIgnored @Injected(\.pinCodeMinimumSize) private var pinCodeMinimumSize: Int

  private var attemptsLeft: Int {
    max(0, attemptsLimit - attempts)
  }

  private func reset() {
    do {
      try resetLoginAttemptCounterUseCase()
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotResetLoginAttemptCounter(error: error))
    }
    pinCode = ""
    errorMessage = nil
    attempts = 0
  }

  private func evaluateAttempts() {
    attempts = getAttempts()

    withAnimation {
      if attemptsLeft < attemptsLimit {
        errorMessage = L10n.settingsGeneralSecurityPrivacyChangePasswordCurrentPasswordErrorNote(attemptsLeft)
      } else {
        errorMessage = nil
      }
    }
  }

  private func getAttempts() -> Int {
    do {
      return try getLoginAttemptCounterUseCase(kind: .appPin)
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotGetLoginAttemptCounter(error: error))
    }
    return 0
  }

  private func handleError(_ error: Error) {
    vibrate()
    var displayCode = ""
    if error as? UniquePassphraseRepositoryError != .missingUniquePassphrase {
      displayCode = " (\(log(error).displayCode))"
    }
    attempts = registerAttempt()

    if attempts >= attemptsLimit {
      return lockWallet()
    }

    let message = L10n.tkSettingsSecurityPrivacyCurrentPasswordInputError(attemptsLeft, displayCode)
    withAnimation {
      errorMessage = message
    }
  }

  private func registerAttempt() -> Int {
    do {
      return try registerLoginAttemptUseCase(kind: .appPin)
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotRegisterLoginAttempt(error: error))
    }
    return attempts + 1
  }

  private func lockWallet() {
    do {
      try lockWalletUseCase()
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotLockWallet(error: error))
    }
    NotificationCenter.default.post(name: .logout, object: nil)
  }
}

// MARK: CurrentPinCodeViewModel.AnalyticsErrorEvent

extension CurrentPinCodeViewModel {
  enum AnalyticsErrorEvent: AnalyticsErrorEventProtocol {
    func error() -> any Error {
      switch self {
      case .couldNotGetLoginAttemptCounter(let error),
           .couldNotLockWallet(let error),
           .couldNotRegisterLoginAttempt(let error),
           .couldNotResetLoginAttemptCounter(let error):
        error
      }
    }

    case couldNotGetLoginAttemptCounter(error: Error)
    case couldNotResetLoginAttemptCounter(error: Error)
    case couldNotRegisterLoginAttempt(error: Error)
    case couldNotLockWallet(error: Error)
  }
}
