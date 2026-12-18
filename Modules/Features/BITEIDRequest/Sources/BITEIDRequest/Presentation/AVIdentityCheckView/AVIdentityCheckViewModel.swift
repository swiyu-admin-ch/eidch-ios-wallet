import BITAVWrapper
import BITCore
import BITEIDRequestShared
import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - AVIdentityCheckViewModel

@MainActor
@Observable
final class AVIdentityCheckViewModel: ViewModel {

  // MARK: Lifecycle

  init(caseId: String) {
    super.init()
    context.caseId = caseId
  }

  // MARK: Internal

  var destination: EIDRequestDestinations?
  private(set) var isLoading = false
  private(set) var timeoutTask: Task<Void, Error>?

  func primaryAction() async {
    guard !isLoading else {
      return
    }
    isLoading = true
    error = nil
    nextDestination = nil

    initializeSDKIfNeeded()

    do {
      guard let caseId = context.caseId else {
        throw EIDRequestError.missingCaseId
      }

      let response = try await startAutoVerificationUseCase.execute(for: caseId)
      context.autoVerificationResponse = response
      context.identityType = identityType(for: response)

      try await compareWalletPairingUseCase(for: caseId)

      guard error == nil else {
        return
      }

      nextDestination = getNextDestination(from: response)
      startInitializationTimeout()
      proceedIfReady()
    } catch {
      handleError(error)
    }
  }

  func onDisappear() {
    avBeam.messageDelegate = nil
  }

  // MARK: Private

  private var error: Error?
  private var nextDestination: EIDRequestDestinations?

  @ObservationIgnored @Injected(\.avBeamAppID) private var avBeamAppID
  @ObservationIgnored @Injected(\.avBeam) private var avBeam: AVBeamProtocol
  @ObservationIgnored @Injected(\.sdkInitializationTimeout) private var sdkInitializationTimeout
  @ObservationIgnored @Injected(\.eidRequestContext) private var context
  @ObservationIgnored @Injected(\.startAutoVerificationUseCase) private var startAutoVerificationUseCase
  @ObservationIgnored @Injected(\.compareWalletPairingUseCase) private var compareWalletPairingUseCase: CompareWalletPairingUseCaseProtocol
  @ObservationIgnored @Injected(\.cancelRequestCaseUseCase) private var cancelRequestCaseUseCase: CancelRequestCaseUseCaseProtocol

  private func initializeSDKIfNeeded() {
    guard !context.isSDKInitialized else {
      return
    }

    avBeam.messageDelegate = self

    let avBeam = avBeam
    let config = AVBeamInitConfig(appId: avBeamAppID)

    Task.detached { [weak self] in
      do {
        try avBeam.initialize(using: config)
      } catch {
        await self?.handleError(error)
      }
    }
  }

  private func startInitializationTimeout() {
    guard !context.isSDKInitialized else {
      return
    }

    timeoutTask = Task { [weak self, sdkInitializationTimeout] in
      try await Task.sleep(nanoseconds: sdkInitializationTimeout)
      self?.handleError(EIDRequestError.sdkInitializationTimeout)
    }
  }

  private func proceedIfReady() {
    guard context.isSDKInitialized, let nextDestination, error == nil else {
      return
    }

    stopLoading()
    destination = nextDestination
  }

  private func stopLoading() {
    timeoutTask?.cancel()
    isLoading = false
  }

  private func handleError(_ newError: Error) {
    guard error == nil else {
      return
    }
    error = newError
    stopLoading()

    switch newError {
    case CompareWalletPairingUseCaseError.invalidPairingCount:
      destination = .error(.invalidPairingCount(log(newError)) { [weak self] navigator in
        Task {
          await self?.cancelRequestCase(navigator: navigator)
        }
      })
    default:
      destination = .error(.retry(log(newError)) { navigator in
        navigator.pop()
      })
    }
  }

  private func identityType(for response: AutoVerificationResponse) -> IdentityType {
    guard response.isNFCRequired else {
      return .identityCard
    }
    return context.identityType ?? .passport
  }

  private func getNextDestination(from response: AutoVerificationResponse) -> EIDRequestDestinations {
    if response.isNFCRequired {
      return .nfcScan
    }
    if response.isScanDocumentRequired {
      return .scanDocumentInformation(isBackEnabled: false)
    }
    if response.isDocumentVideoRecordingRequired {
      return .recordDocumentInformation
    }

    return .avIntroSelfieVideo
  }

  private func cancelRequestCase(navigator: Navigator) async {
    guard let caseId = context.caseId else {
      return
    }

    try? await cancelRequestCaseUseCase(for: caseId)
    navigator.dismiss()
  }
}

// MARK: AVBeamMessageDelegate

extension AVIdentityCheckViewModel: AVBeamMessageDelegate {
  func didReceiveError(error: AVBeamError) {
    handleError(error)
  }

  func didReceiveNotification(notification: AVBeamNotification) {
    switch notification {
    case .initialized:
      context.isSDKInitialized = true
      proceedIfReady()
    default: break
    }
  }
}
