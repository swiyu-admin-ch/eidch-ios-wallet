import BITAnalytics
import BITAppInfo
import BITCore
import BITEntities
import BITL10n
import Combine
import FactoryKit
import LocalAuthentication
import SwiftUI

// MARK: - LoginViewModel

@MainActor
@Observable
public class LoginViewModel: ViewModel {

  // MARK: Lifecycle

  init(mode: AuthenticationMode, state: ViewState = .loginBiometrics) {
    self.mode = mode
    self.state = state
    super.init()

    updateBiometricContext()
    configureObservers()
    restoreAttempts()
    evaluateLockedWallet()

    if case .login = mode {
      NotificationCenter.default.post(name: .loginRequired, object: nil)
    }
  }

  // MARK: Public

  public enum ViewState {
    case loginBiometrics
    case loginPassword
    case locked
    case authenticated
    case cancelled
  }

  public var state: ViewState

  public func authenticate() async {
    guard case .confirmation = mode else { return }

    stopCountdown()
    state = .loginBiometrics
    pinCode = ""
    pinCodeErrorCode = nil
    isBiometricTriggered = false
    updateBiometricContext()
    restoreAttempts()
    evaluateLockedWallet()

    guard state == .loginBiometrics else { return }
    await promptBiometricAuthentication()
  }

  public func cancel() {
    state = .cancelled
    pinCode = ""
    stopCountdown()
  }

  // MARK: Internal

  enum AuthenticationMode {
    case login(LoginRouterRoutes)
    case confirmation
  }

  var isBiometricAuthenticationAvailable = false
  var isBiometricTriggered = false
  var biometricType = BiometricType.faceID
  var biometricAttempts = 0
  var attempts = 0
  var countdown: TimeInterval?
  var pinCode: PinCode = ""

  var inputFieldMessage: String? {
    guard state == .loginPassword, let pinCodeErrorCode else { return nil }
    return L10n.tkGlobalPasswordInputErrorIncorrect(attemptsLeft, pinCodeErrorCode)
  }

  var passwordAccessibilityLabel: String {
    guard attempts > 0 else { return L10n.tkLoginPasswordAlt }
    return "\(remainingAttemptsMessage) \(L10n.tkLoginPasswordAlt)"
  }

  var timeLeft: String? {
    guard let countdown else { return nil }
    let date = Date(timeInterval: countdown, since: .now)
    let timeLeft = date.timeIntervalSince(.now)
    let formatter = DateComponentsFormatter()
    formatter.allowedUnits = timeLeft <= 60 ? [.second] : [.minute]
    let value = formatter.string(from: timeLeft) ?? ""
    let message = timeLeft <= 60 ? L10n.tkLoginLockedBodySecondsIos(value) : L10n.tkLoginLockedBodyIos(value)
    guard attempts >= attemptsLimit else { return message }
    return message + (pinCodeErrorCode ?? "")
  }

  var attemptsLeft: Int {
    max(0, attemptsLimit - attempts)
  }

  var isLocked: Bool {
    guard let countdown else { return false }
    return countdown >= 1 && countdown <= lockDelay
  }

  func openHelp() {
    guard let url = URL(string: L10n.tkLoginLockedSecondarybuttonValue) else { return }
    UIApplication.shared.open(url)
  }

  func pinCodeAuthentication() {
    guard !pinCode.isEmpty else { return }
    if case .confirmation = mode {
      guard state == .loginPassword else { return }
    }

    do {
      switch mode {
      case .login:
        try useCases.loginPinCode(from: pinCode)
      case .confirmation:
        try useCases.getUniquePassphraseUseCase(from: pinCode)
      }
      didLogin()
    } catch {
      handlePinCodeError(error)
    }
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.loginUseCases) private var useCases: LoginUseCasesProtocol
  @ObservationIgnored @Injected(\.awaitTimeBeforeBiometrics) private var awaitTimeOnAppear: UInt64
  @ObservationIgnored @Injected(\.attemptsLimit) private var attemptsLimit: Int
  @ObservationIgnored @Injected(\.lockDelay) private var lockDelay: TimeInterval
  @ObservationIgnored @Injected(\.pinCodeSize) private var pinCodeSize: Int
  @ObservationIgnored @Injected(\.warmDatabaseUseCase) private var warmDatabaseUseCase: WarmDatabaseUseCaseProtocol
  @ObservationIgnored @Injected(\.analytics) private var analytics

  @ObservationIgnored private var timer: Timer?

  private var pinCodeErrorCode: String?
  private let mode: AuthenticationMode

  private var remainingAttemptsMessage: String {
    L10n.tkGlobalPasswordInputErrorIncorrect(attemptsLeft, "")
  }

  private func configureObservers() {
    NotificationCenter.default.addObserver(forName: .willEnterForeground, object: nil, queue: .main) { [weak self] _ in
      Task { @MainActor in
        self?.startCountdown()
      }
    }

    NotificationCenter.default.addObserver(forName: .didEnterBackground, object: nil, queue: .main) { [weak self] _ in
      Task { @MainActor in
        self?.stopCountdown()
      }
    }
  }

  private func didLogin() {
    state = .authenticated

    unlockApp()

    guard case .login(let router) = mode else { return }

    Task {
      await warmDatabaseUseCase()
      if let versionEnforcement = await checkVersionEnforcement() {
        return router.versionEnforcement(versionEnforcement, delegate: self)
      }

      close()
    }
  }

  private func close() {
    guard case .login(let router) = mode else { return }

    router.close(onComplete: {
      NotificationCenter.default.post(name: .didLoginClose, object: nil)
    })
  }

  private func handlePinCodeError(_ error: Error) {
    vibrate()
    pinCodeErrorCode = switch error {
    case UniquePassphraseRepositoryError.missingUniquePassphrase:
      ""
    default:
      " (\(log(error).displayCode))"
    }

    withAnimation {
      pinCode = ""
      attempts = registerLoginAttempt(kind: .appPin)
      if attempts >= attemptsLimit {
        lockApp()
      }
    }
  }

  private func resetState() {
    stopCountdown()
    withAnimation {
      resetAttempts()
      pinCode = ""
      countdown = nil
      pinCodeErrorCode = nil
      isBiometricTriggered = false
    }
  }

  private func resetAttempts() {
    do {
      try useCases.resetLoginAttemptCounterUseCase()
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotResetLoginAttemptCounter(error: error))
    }

    attempts = 0
    biometricAttempts = 0
  }
}

// MARK: - Lock login

extension LoginViewModel {

  private func startCountdown() {
    guard timer == nil, state == .locked else { return }

    countdown = useCases.getLockedWalletTimeLeftUseCase()

    if let countdown, countdown <= 0 {
      state = .loginPassword
      unlockApp()
    }

    timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
      Task { @MainActor [weak self] in
        guard let self else { return }
        countdown = useCases.getLockedWalletTimeLeftUseCase()

        if !isLocked {
          state = .loginPassword
          unlockApp()
        }
      }
    }
  }

  private func stopCountdown() {
    timer?.invalidate()
    timer = nil
  }

  private func evaluateLockedWallet() {
    countdown = useCases.getLockedWalletTimeLeftUseCase()

    let tooManyAttempts = attempts >= attemptsLimit || biometricAttempts >= attemptsLimit

    if isLocked {
      return handleLockedWallet()
    }

    guard let countdown else { return }

    let deviceWasRebooted = countdown > lockDelay && tooManyAttempts
    let countdownFinishedWhenAppKilled = countdown < 1 && tooManyAttempts

    if deviceWasRebooted {
      lockApp() // re-lock the app
    } else if countdownFinishedWhenAppKilled {
      unlockApp()
      state = .loginPassword
    }
  }

  private func unlockApp() {
    do {
      try useCases.unlockWalletUseCase()
      resetState()
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotUnlockWallet(error: error))
    }
  }

  private func lockApp() {
    do {
      try useCases.lockWalletUseCase()
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotLockWallet(error: error))
    }
    handleLockedWallet()
  }

  private func handleLockedWallet() {
    state = .locked
    switch mode {
    case .login:
      startCountdown()
    case .confirmation:
      NotificationCenter.default.post(name: .logout, object: nil)
    }
  }

  private func restoreAttempts() {
    attempts = getLoginAttempts(kind: .appPin)
    biometricAttempts = getLoginAttempts(kind: .biometric)
  }

  private func getLoginAttempts(kind: AuthMethod) -> Int {
    do {
      return try useCases.getLoginAttemptCounterUseCase(kind: kind)
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotGetLoginAttemptCounter(error: error))
    }
    return 0
  }

  private func registerLoginAttempt(kind: AuthMethod) -> Int {
    do {
      return try useCases.registerLoginAttemptUseCase(kind: kind)
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotRegisterLoginAttempt(error: error))
    }

    return switch kind {
    case .appPin:
      attempts + 1
    case .biometric:
      biometricAttempts + 1
    }
  }
}

// MARK: - Version enforcement

extension LoginViewModel {

  private func checkVersionEnforcement() async -> VersionEnforcement? {
    do {
      return try await useCases.fetchVersionEnforcementUseCase()
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotFetchVersionEnforcement(error: error))
      return nil
    }
  }
}

// MARK: - Biometrics

extension LoginViewModel {

  // MARK: Internal

  func biometricViewDidAppear() {
    Task {
      try? await Task.sleep(nanoseconds: awaitTimeOnAppear)
      await promptBiometricAuthentication()
    }
  }

  func promptBiometricAuthentication() async {
    guard
      isBiometricAuthenticationAvailable,
      !isBiometricTriggered
    else { return }

    isBiometricTriggered = true
    do {
      switch mode {
      case .login:
        try await useCases.loginBiometric()
      case .confirmation:
        try await useCases.requestBiometricAuthUseCase(
          reason: L10n.biometricSetupReason,
          context: LAContext())
      }
      didLogin()
    } catch {
      if case .confirmation = mode, state == .cancelled {
        cancel()
        return
      }
      handleBiometricError(error)
    }
  }

  // MARK: Private

  private func handleBiometricError(_ error: Error) {
    switch error as? AuthError {
    case .LAContextError: break // expected, don't log
    default: _ = log(error)
    }
    isBiometricTriggered = false
    guard state != .locked else { return }

    state = .loginPassword
    biometricAttempts = registerLoginAttempt(kind: .biometric)
    if biometricAttempts >= attemptsLimit {
      lockApp()
    }
  }

  private func updateBiometricContext() {
    isBiometricAuthenticationAvailable =
      useCases.getBiometricStateUseCase() == .enabled &&
      !useCases.isBiometricInvalidatedUseCase()

    biometricType = useCases.getBiometricTypeUseCase()

    if biometricType == .none || !isBiometricAuthenticationAvailable {
      state = .loginPassword
    }
  }
}

// MARK: Vibrating

extension LoginViewModel: Vibrating {}

// MARK: @MainActor VersionEnforcementDelegate

extension LoginViewModel: @MainActor VersionEnforcementDelegate {
  public func didDismissVersionEnforcement() {
    close()
  }
}

// MARK: LoginViewModel.AnalyticsErrorEvent

extension LoginViewModel {

  enum AnalyticsErrorEvent: AnalyticsErrorEventProtocol {

    case couldNotGetLoginAttemptCounter(error: Error)
    case couldNotRegisterLoginAttempt(error: Error)
    case couldNotResetLoginAttemptCounter(error: Error)
    case couldNotLockWallet(error: Error)
    case couldNotUnlockWallet(error: Error)
    case couldNotFetchVersionEnforcement(error: Error)

    func error() -> any Error {
      switch self {
      case .couldNotFetchVersionEnforcement(let error),
           .couldNotGetLoginAttemptCounter(let error),
           .couldNotLockWallet(let error),
           .couldNotRegisterLoginAttempt(let error),
           .couldNotResetLoginAttemptCounter(let error),
           .couldNotUnlockWallet(let error):
        error
      }
    }
  }
}
