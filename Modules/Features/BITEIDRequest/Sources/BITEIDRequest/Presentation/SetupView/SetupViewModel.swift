import BITAppAuth
import BITAVWrapper
import BITCore
import FactoryKit
import Foundation
import NavigatorUI
import Observation

// MARK: - SetupViewModel

@Observable
@MainActor
class SetupViewModel: ViewModel {

  // MARK: Internal

  override var errorPrefix: String {
    "STP"
  }

  var destination: EIDRequestDestinations?

  func fetchAttestations() async {
    guard let context = userSession.context else {
      return destination = .error(.retry(log(UserSessionError.notLoggedIn)) { navigator in
        navigator.pop()
      })
    }

    error = nil
    isSDKInitialized = false
    isAttestationValidated = false
    avBeam.messageDelegate = self

    let avBeam = avBeam
    let config = AVBeamInitConfig(appId: avBeamAppID)

    avBeam.shutdown()

    Task.detached { [weak self] in
      do {
        try avBeam.initialize(using: config)
      } catch {
        await self?.handleError(error)
      }
    }

    do {
      try await validateDeviceSecurityRequirementsUseCase(context)
      isAttestationValidated = true
      proceedIfReady()
    } catch {
      handleError(error)
    }
  }

  func cancelInitialization(_ navigator: Navigator) {
    avBeam.shutdown()
    navigator.dismiss()
  }

  func onDisappear() {
    avBeam.messageDelegate = nil
  }

  // MARK: Private

  private var error: Error?
  private var isSDKInitialized = false
  private var isAttestationValidated = false

  @ObservationIgnored @Injected(\.avBeamAppID) private var avBeamAppID
  @ObservationIgnored @Injected(\.avBeam) private var avBeam: AVBeamProtocol
  @ObservationIgnored @Injected(\.userSession) private var userSession: Session
  @ObservationIgnored @Injected(\.eidRequestContext) private var eidRequestContext
  @ObservationIgnored @Injected(\.validateDeviceSecurityRequirementsUseCase) private var validateDeviceSecurityRequirementsUseCase

  private func proceedIfReady() {
    guard isAttestationValidated, isSDKInitialized, error == nil else {
      return
    }

    eidRequestContext.isSDKInitialized = isSDKInitialized
    destination = .legalRepresentant
  }

  private func handleError(_ newError: Error) {
    guard error == nil else {
      return
    }
    error = newError

    let errorEvent = log(newError)

    switch newError {
    case ValidateDeviceSecurityRequirementsUseCaseError.invalidClientAttestation:
      return destination = .error(.clientAttestation(errorEvent))
    case ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation:
      return destination = .error(.keyAttestation(errorEvent))
    case ValidateDeviceSecurityRequirementsUseCaseError.attestationServiceDeactivated,
         ValidateDeviceSecurityRequirementsUseCaseError.attestationTimeout:
      return destination = .error(.attestationService(errorEvent))
    default:
      return destination = .error(.retry(errorEvent) { navigator in
        navigator.pop()
      })
    }
  }
}

// MARK: AVBeamMessageDelegate

extension SetupViewModel: AVBeamMessageDelegate {

  func didReceiveError(error: AVBeamError) {
    handleError(error)
  }

  func didReceiveNotification(notification: AVBeamNotification) {
    switch notification {
    case .initialized:
      isSDKInitialized = true
      proceedIfReady()
    default: break
    }
  }
}
