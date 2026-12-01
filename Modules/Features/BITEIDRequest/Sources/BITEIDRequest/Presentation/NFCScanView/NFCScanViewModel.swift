import BITAnalytics
import BITAVWrapper
import BITCore
import BITEIDRequestShared
import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import Foundation
import NavigatorUI

// MARK: - NFCScanViewModel

@MainActor
@Observable
final class NFCScanViewModel: ViewModel {

  // MARK: Lifecycle

  override init() {
    super.init()
    avBeam.messageDelegate = self
    avBeam.nfcDelegate = self
  }

  // MARK: Internal

  enum State {
    case loading
    case ready
  }

  var state = State.loading
  var destination: EIDRequestDestinations?

  var identityType: IdentityType {
    context.identityType ?? .passport
  }

  var title: String {
    switch identityType {
    case .passport: L10n.eidRequestNfcScanPassportTitle
    case .identityCard: L10n.eidRequestNfcScanSwissIdTitle
    case .foreignerPermit: L10n.eidRequestNfcScanResidentPermitTitle
    }
  }

  func checkInitializationState() {
    switch avBeam.state {
    case .notInitialized:
      avBeam.shutdown()
      do {
        let config = AVBeamInitConfig(appId: avBeamAppID)
        try avBeam.initialize(using: config)
      } catch {
        handleError(error) { navigator in
          navigator.pop()
        }
      }

    case .initializing:
      state = .loading

    case .initialized:
      state = .ready
    }
  }

  func startNFCScan() async {
    do {
      guard let caseId = context.caseId else {
        throw EIDRequestError.missingCaseId
      }

      guard let authenticationToken = context.autoVerificationResponse?.jwt else {
        throw EIDRequestError.missingAuthenticationToken
      }

      let config = try await avBeamNFCConfigurator.configure(for: caseId, authenticationToken: authenticationToken)

      NotificationCenter.default.post(name: .permissionAlertPresented, object: nil)
      try avBeam.startNfcScan(config: config)
    } catch {
      NotificationCenter.default.post(name: .permissionAlertFinished, object: nil)
      handleError(error) { [weak self] navigator in
        navigator.pop()
        Task {
          await self?.startNFCScan()
        }
      }
    }
  }

  // MARK: Private

  private var failedNFCScanAttempts = 0
  private var scanResult: AVBeamPackageResult?

  @ObservationIgnored @Injected(\.avBeam) private var avBeam: AVBeamProtocol
  @ObservationIgnored @Injected(\.avBeamAppID) private var avBeamAppID: String
  @ObservationIgnored @Injected(\.analytics) private var analytics: AnalyticsProtocol
  @ObservationIgnored @Injected(\.eidRequestContext) private var context: EIDRequestContext
  @ObservationIgnored @Injected(\.maxFailedNFCScanAttempts) private var maxFailedNFCScanAttempts: Int
  @ObservationIgnored @Injected(\.avBeamNFCConfigurator) private var avBeamNFCConfigurator: AVBeamNFCConfiguratorProtocol
}

// MARK: AVBeamMessageDelegate

extension NFCScanViewModel: AVBeamMessageDelegate {
  func didReceiveError(error: AVBeamError) {
    log(error)
  }

  func didReceiveNotification(notification: AVBeamNotification) {
    switch notification {
    case .initialized:
      state = .ready
    default: break
    }
  }
}

// MARK: AVBeamNfcDelegate

extension NFCScanViewModel: AVBeamNfcDelegate {
  func didCompleteNfcScan(packageResult: AVBeamPackageResult) {
    NotificationCenter.default.post(name: .permissionAlertFinished, object: nil)

    guard packageResult.data.nfcError == .none else {
      if packageResult.data.nfcError == .nfcSessionInvalidated {
        return
      } // nfc timeout - do nothing.
      return handleScanFailure(packageResult.data.nfcError)
    }

    guard packageResult.data.errorCode == .none else {
      return handleScanFailure(packageResult.data.errorCode)
    }

    scanResult = packageResult
    failedNFCScanAttempts = 0

    if let scanResult {
      destination = .nfcScanResult(scanResult)
    }
  }
}

// MARK: - Error Handling

extension NFCScanViewModel {
  private func handleError(_ error: Error, retryAction: @escaping NavigatorAction) {
    guard let avBeamError = error as? AVBeamError else {
      return destination = .error(.retry(log(error), retryAction))
    }

    destination = .error(.avBeam(avBeamError, retryAction: retryAction))
  }

  private func handleScanFailure(_ error: Error) {
    let errorEvent = log(error)
    failedNFCScanAttempts += 1

    if failedNFCScanAttempts == maxFailedNFCScanAttempts {
      log(EIDRequestError.nfcScanAttemptsExhausted)
    }

    if let avBeamError = error as? AVBeamError, case .critical = avBeamError.errorType {
      return destination = .error(.critical(avBeamError))
    }

    let retryAction: NavigatorAction = { [weak self] navigator in
      self?.retryNFCScan(navigator)
    }

    guard failedNFCScanAttempts >= maxFailedNFCScanAttempts else {
      return destination = .error(.nfcScanFailed(errorEvent, retryAction))
    }

    destination = .error(.nfcScanAttemptsExhausted(errorEvent, retryAction))
  }

  private func retryNFCScan(_ navigator: Navigator) {
    analytics.log(event: EIDRequestAnalyticsEvent.nfcScanRetry(attemptNumber: failedNFCScanAttempts + 1))
    navigator.pop()
    Task {
      await startNFCScan()
    }
  }
}
