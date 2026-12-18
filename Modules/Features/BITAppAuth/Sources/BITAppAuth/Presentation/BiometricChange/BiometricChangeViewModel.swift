import BITAnalytics
import BITCore
import BITL10n
import FactoryKit
import SwiftUI

// MARK: - BiometricChangeViewModel

@MainActor
@Observable
final class BiometricChangeViewModel: ViewModel, Vibrating {

  // MARK: Lifecycle

  init(router: BiometricChangeRouterRoutes) {
    self.router = router
    super.init()

    biometricType = getBiometricTypeUseCase()
    evaluateBiometrics()
    evaluateAttempts()
  }

  // MARK: Internal

  enum State {
    case password
    case disabledBiometrics
  }

  enum InputFieldState {
    case normal
    case error
  }

  var router: BiometricChangeRouterRoutes

  var inputFieldMessage: String?
  var attempts = 0
  var inputFieldState = InputFieldState.normal
  var biometricType = BiometricType.none
  var state = State.password

  var title: String {
    isBiometricEnabled ? L10n.settingsGeneralSecurityPrivacyBiometricsDisableScreenTitle(biometricType.text) : L10n.tkSettingsSecurityPrivacyBiometricsEnablePrimary(biometricType.text)
  }

  var isSubmitEnabled: Bool {
    trimmedPinCode.count >= pinCodeMinimumSize
  }

  var pinCode = "" {
    didSet {
      guard userDidRequestValidation else { return }
      inputFieldState = .normal
    }
  }

  @MainActor
  func submit() async {
    do {
      userDidRequestValidation = true
      let uniquePassphrase = try getUniquePassphraseUseCase(from: trimmedPinCode)
      try await changeBiometricStatusUseCase(with: uniquePassphrase)
      reset()

      evaluateBiometrics()

      router.delegate?.didBiometricStatusChange(to: isBiometricEnabled)
      router.pop()
    } catch {
      handleError(error)
    }
  }

  func onAppear() {
    evaluateBiometrics()
    evaluateAttempts()
  }

  func openSettings() {
    router.externalSettings()
  }

  // MARK: Private

  private var isBiometricEnabled = false
  private var userDidRequestValidation = false

  @ObservationIgnored @Injected(\.getUniquePassphraseUseCase) private var getUniquePassphraseUseCase: GetUniquePassphraseUseCaseProtocol
  @ObservationIgnored @Injected(\.lockWalletUseCase) private var lockWalletUseCase: LockWalletUseCaseProtocol
  @ObservationIgnored @Injected(\.registerLoginAttemptUseCase) private var registerLoginAttemptUseCase: RegisterLoginAttemptUseCaseProtocol
  @ObservationIgnored @Injected(\.getLoginAttemptCounterUseCase) private var getLoginAttemptCounterUseCase: GetLoginAttemptCounterUseCaseProtocol
  @ObservationIgnored @Injected(\.resetLoginAttemptCounterUseCase) private var resetLoginAttemptCounterUseCase: ResetLoginAttemptCounterUseCaseProtocol
  @ObservationIgnored @Injected(\.attemptsLimit) private var attemptsLimit: Int
  @ObservationIgnored @Injected(\.changeBiometricStatusUseCase) private var changeBiometricStatusUseCase: ChangeBiometricStatusUseCaseProtocol
  @ObservationIgnored @Injected(\.getBiometricStateUseCase) private var getBiometricStateUseCase: GetBiometricStateUseCaseProtocol
  @ObservationIgnored @Injected(\.getBiometricTypeUseCase) private var getBiometricTypeUseCase: GetBiometricTypeUseCaseProtocol
  @ObservationIgnored @Injected(\.pinCodeMinimumSize) private var pinCodeMinimumSize: Int
  @ObservationIgnored @Injected(\.analytics) private var analytics

  private var attemptsLeft: Int {
    max(0, attemptsLimit - attempts)
  }

  private var trimmedPinCode: String {
    pinCode.trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private func reset() {
    do {
      try resetLoginAttemptCounterUseCase()
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotResetLoginAttemptCounter(error: error))
    }
    pinCode = ""
    inputFieldState = .normal
    inputFieldMessage = nil
    attempts = 0
  }

  private func evaluateBiometrics() {
    let biometricState = getBiometricStateUseCase()
    isBiometricEnabled = biometricState == .enabled

    withAnimation {
      state = switch biometricState {
      case .disabled,
           .enabled:
        .password
      default:
        .disabledBiometrics
      }
    }
  }

  private func evaluateAttempts() {
    attempts = getAttempts()

    withAnimation {
      if attemptsLeft < attemptsLimit {
        inputFieldMessage = L10n.tkGlobalPasswordInputErrorIncorrect(attemptsLeft, "")
      } else {
        inputFieldState = .normal
        inputFieldMessage = nil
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
    var displayCode = ""
    switch error {
    case ChangeBiometricStatusError.userCancel:
      reset()
      return
    case UniquePassphraseRepositoryError.missingUniquePassphrase:
      displayCode = ""
    default:
      displayCode = " (\(log(error).displayCode))"
    }

    vibrate()
    inputFieldState = .error
    attempts = registerAttempt()

    if attempts >= attemptsLimit {
      return lockWallet()
    }

    let message = L10n.tkGlobalPasswordInputErrorIncorrect(attemptsLeft, displayCode)
    withAnimation {
      inputFieldMessage = message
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

// MARK: BiometricChangeViewModel.AnalyticsErrorEvent

extension BiometricChangeViewModel {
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
