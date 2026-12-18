import BITAVWrapper
import BITEIDRequestShared
import BITPushNotification
import FactoryKit
import Foundation
import Spyable


@Spyable(behindPreprocessorFlag: "DEBUG") @MainActor
protocol EIDRequestFlowCoordinatorProtocol: AnyObject, Sendable {
  func getNextDestination(for requestCase: EIDRequestCase) async -> EIDRequestDestinations?
  func getNextDestinationAfterApply(for requestCase: EIDRequestCase) -> EIDRequestDestinations?
  func cleanup()
}


@MainActor
class EIDRequestFlowCoordinator: EIDRequestFlowCoordinatorProtocol {

  // MARK: Internal

  func getNextDestination(for requestCase: EIDRequestCase) async -> EIDRequestDestinations? {
    guard requestCase.state != nil else {
      return nil
    }

    let pushPermissionStatus = await getPushPermissionStatusUseCase()

    return switch pushPermissionStatus {
    case .authorized,
         .ephemeral,
         .provisional:
      getNextDestinationAfterApply(for: requestCase)
    case .denied,
         .notDetermined:
      .pushPermission(requestCase)
    @unknown default:
      .pushPermission(requestCase)
    }
  }

  func getNextDestinationAfterApply(for requestCase: EIDRequestCase) -> EIDRequestDestinations? {
    guard let viewState = try? RequestCaseViewState(requestCase) else {
      return nil
    }

    context.caseId = requestCase.id

    if !viewState.isLegalRepresentantConsentVerified {
      return .legalRepresentantConsent(caseId: requestCase.id)
    }

    switch viewState {
    case .inQueue(let state):
      return .queueInformation(state.onlineSessionStartOpenAt)
    case .readyForOnlineSession:
      return .walletPairing(caseId: requestCase.id)
    default:
      return nil
    }
  }

  func cleanup() {
    shutdownAVBeam()
    cleanupContext()
  }

  // MARK: Private

  @Injected(\.eidRequestContext) private var context
  @Injected(\.avBeam) private var avBeam: AVBeamProtocol
  @Injected(\.getPushPermissionStatusUseCase) private var getPushPermissionStatusUseCase: GetPushPermissionStatusUseCaseProtocol

  private func shutdownAVBeam() {
    avBeam.stopCaptureFace()
    avBeam.stopRecordDocument()
    avBeam.stopScanDocument()
    try? avBeam.stopCamera()
    avBeam.shutdown()
  }

  private func cleanupContext() {
    context.hasLegalRepresentant = false
    context.identityType = nil
    context.caseId = nil
    context.autoVerificationResponse = nil
    context.isSDKInitialized = false
  }
}
