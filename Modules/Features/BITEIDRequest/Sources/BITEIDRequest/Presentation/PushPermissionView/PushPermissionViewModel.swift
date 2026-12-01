import BITCore
import BITEIDRequestShared
import FactoryKit
import Observation

@Observable @MainActor
final class PushPermissionViewModel: ViewModel {

  // MARK: Lifecycle

  init(_ requestCase: EIDRequestCase) {
    self.requestCase = requestCase
  }

  // MARK: Internal

  override var errorPrefix: String {
    "PUP"
  }

  var isNavigationCloseTriggered = false
  var destination: EIDRequestDestinations?

  func continueNavigation(withPush: Bool) async {
    do {
      if withPush {
        try await enablePushNotificationsUseCase(for: requestCase.id)
      }

      continueNavigation()
    } catch {
      presentError(error)
    }
  }

  func presentError(_ error: Error) {
    destination = .error(.pushPermission(log(error), retryAction: { navigator in
      navigator.pop()
    }, skipAction: { navigator in
      navigator.pop()
      self.continueNavigation()
    }))
  }

  // MARK: Private

  private let requestCase: EIDRequestCase

  @ObservationIgnored @Injected(\.eidRequestFlowCoordinator) private var coordinator
  @ObservationIgnored @Injected(\.enablePushNotificationsUseCase) private var enablePushNotificationsUseCase: EnablePushNotificationsUseCaseProtocol

  private func continueNavigation() {
    guard let destination = coordinator.getNextDestinationAfterApply(for: requestCase) else {
      return isNavigationCloseTriggered = true
    }

    self.destination = destination
  }
}
