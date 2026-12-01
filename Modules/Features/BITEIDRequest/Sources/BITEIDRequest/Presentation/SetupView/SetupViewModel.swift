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
      return destination = .error(.retry(log(UserSessionError.notLoggedIn), { navigator in
        navigator.pop()
      }))
    }

    let startTime = Date()

    do {
      Task.detached { [weak self] in
        guard let self else {
          return
        }

        try? await avBeam.initialize(using: AVBeamInitConfig(appId: avBeamAppID))
      }

      try await validateDeviceSecurityRequirementsUseCase(context)

      await applyMinimumDelay(startTime: startTime)

      return destination = .legalRepresentant
    } catch {
      return await handleError(error, startTime: startTime)
    }
  }

  func cancelInitialization(_ navigator: Navigator) {
    avBeam.shutdown()
    navigator.dismiss()
  }

  // MARK: Private

  private let minimumDelayInSeconds: TimeInterval = 2.0

  @ObservationIgnored @Injected(\.avBeamAppID) private var avBeamAppID
  @ObservationIgnored @Injected(\.avBeam) private var avBeam: AVBeamProtocol
  @ObservationIgnored @Injected(\.userSession) private var userSession: Session
  @ObservationIgnored @Injected(\.validateDeviceSecurityRequirementsUseCase) private var validateDeviceSecurityRequirementsUseCase

  // MARK: - Delay Management

  private func applyMinimumDelay(startTime: Date) async {
    let elapsedTime = calculateElapsedTime(startTime: startTime)
    let remainingDelay = calculateRemainingDelay(elapsedTime: elapsedTime)

    if remainingDelay > 0 {
      await sleepForDuration(remainingDelay)
    }
  }

  private func calculateElapsedTime(startTime: Date) -> TimeInterval {
    Date().timeIntervalSince(startTime)
  }

  private func calculateRemainingDelay(elapsedTime: TimeInterval) -> TimeInterval {
    max(0, minimumDelayInSeconds - elapsedTime)
  }

  private func sleepForDuration(_ duration: TimeInterval) async {
    let nanoseconds = UInt64(duration * 1_000_000_000)
    try? await Task.sleep(nanoseconds: nanoseconds)
  }

  private func handleError(_ error: Error, startTime: Date) async {
    await applyMinimumDelay(startTime: startTime)

    let errorEvent = log(error)

    switch error {
    case ValidateDeviceSecurityRequirementsUseCaseError.invalidClientAttestation:
      return destination = .error(.clientAttestation(errorEvent))
    case ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation:
      return destination = .error(.keyAttestation(errorEvent))
    case ValidateDeviceSecurityRequirementsUseCaseError.attestationServiceDeactivated,
         ValidateDeviceSecurityRequirementsUseCaseError.attestationTimeout:
      return destination = .error(.attestationService(errorEvent))
    default:
      return destination = .error(.retry(errorEvent, { navigator in
        navigator.pop()
      }))
    }
  }
}
