import BITAVWrapper
import BITCore
import BITEIDRequestShared
import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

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

  @MainActor
  func primaryAction() async {
    do {
      guard let caseId = context.caseId else {
        throw EIDRequestError.missingCaseId
      }

      async let avBeamInit = Task.detached { [weak avBeam, avBeamAppID] in
        try avBeam?.initialize(using: AVBeamInitConfig(appId: avBeamAppID))
      }.result
      async let startAutoVerification = startAutoVerificationUseCase.execute(for: caseId)

      let (_, response) = try await (avBeamInit, startAutoVerification)
      context.autoVerificationResponse = response
      context.identityType = identityType(for: response)

      try await compareWalletPairingUseCase(for: caseId)

      destination = getNextDestination(from: response)
    } catch CompareWalletPairingUseCaseError.invalidPairingCount {
      destination = .error(.invalidPairingCount(log(CompareWalletPairingUseCaseError.invalidPairingCount)) { [weak self] navigator in
        Task {
          await self?.cancelRequestCase(navigator: navigator)
        }
      })
    } catch {
      destination = .error(.retry(log(error), { navigator in
        navigator.pop()
      }))
    }
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.avBeamAppID) private var avBeamAppID
  @ObservationIgnored @Injected(\.avBeam) private var avBeam: AVBeamProtocol
  @ObservationIgnored @Injected(\.eidRequestContext) private var context
  @ObservationIgnored @Injected(\.startAutoVerificationUseCase) private var startAutoVerificationUseCase
  @ObservationIgnored @Injected(\.compareWalletPairingUseCase) private var compareWalletPairingUseCase: CompareWalletPairingUseCaseProtocol
  @ObservationIgnored @Injected(\.cancelRequestCaseUseCase) private var cancelRequestCaseUseCase: CancelRequestCaseUseCaseProtocol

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
    navigator.returnToHomeSafely()
  }
}
