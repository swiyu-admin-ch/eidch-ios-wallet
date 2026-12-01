import BITCore
import BITTheming
import FactoryKit
import Foundation

@MainActor
@Observable
final class WalletPairingViewModel: ViewModel {

  // MARK: Lifecycle

  init(caseId: String) {
    self.caseId = caseId
    super.init()
  }

  // MARK: Internal

  var isPairing = false
  var destination: EIDRequestDestinations?

  func primaryAction() async {
    isPairing = true
    defer { isPairing = false }

    do {
      try await startOnlineSession(for: caseId)

      let pairingId = try await pairWalletUseCase.execute(for: caseId)
      try await saveWalletPairingIdUseCase(pairingId, forRequestCase: caseId)

      destination = .avIdentityCheck(caseId: caseId)
    } catch {
      handle(error: error)
    }
  }

  func secondaryAction() async {
    do {
      try await startOnlineSession(for: caseId)
      destination = .walletPairingList(caseId: caseId)
    } catch {
      handle(error: error)
    }
  }

  // MARK: Private

  private let caseId: String

  @ObservationIgnored @Injected(\.pairWalletUseCase) private var pairWalletUseCase: PairWalletUseCaseProtocol
  @ObservationIgnored @Injected(\.startOnlineSessionUseCase) private var startOnlineSessionUseCase: StartOnlineSessionUseCaseProtocol
  @ObservationIgnored @Injected(\.saveWalletPairingIdUseCase) private var saveWalletPairingIdUseCase: SaveWalletPairingIdUseCaseProtocol
  @ObservationIgnored @Injected(\.resetRequestCasePairingUseCase) private var resetRequestCasePairingUseCase: ResetRequestCasePairingUseCaseProtocol

  private func handle(error: Error) {
    destination = .error(.retry(log(error), { navigator in
      navigator.pop()
    }))
  }

  private func startOnlineSession(for caseId: String) async throws {
    try await resetRequestCasePairingUseCase(for: caseId)
    try await startOnlineSessionUseCase.execute(for: caseId)
  }

}
