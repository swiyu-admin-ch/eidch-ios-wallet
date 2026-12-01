import BITCore
import BITL10n
import BITOpenID
import BITPresentation
import BITQRCode
import FactoryKit
import Foundation
import NavigatorUI

// MARK: - ProximityEngagementViewModel

@MainActor
@Observable
final class ProximityEngagementViewModel: ViewModel, Vibrating {

  // MARK: Lifecycle

  isolated deinit {
    proximityTask?.cancel()
  }

  // MARK: Internal

  enum State {
    case loading
    case qrCode(String)
    case error(_ error: Error, errorCode: String)
  }

  var state = State.loading
  var destination: InvitationDestinations?

  func start() {
    guard proximityTask == nil else { return }
    state = .loading
    startObservingState()
  }

  func closeErrorView() {
    destination = nil
    proximityTask?.cancel()
    proximityTask = nil
    start()
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.startProximityEngagementUseCase) private var startProximityEngagementUseCase: StartProximityEngagementUseCaseProtocol
  @ObservationIgnored @Injected(\.invitationErrorMapper) private var invitationErrorMapper: InvitationErrorMapping

  @ObservationIgnored private var proximityTask: Task<Void, Never>?

  private func startObservingState() {
    proximityTask?.cancel()

    proximityTask = Task { @MainActor [weak self] in
      guard let stream = self?.startProximityEngagementUseCase() else { return }

      do {
        for try await event in stream {
          try self?.handleProximityEvent(event)
        }
      } catch is CancellationError {
        // ignore
      } catch {
        self?.handleError(error)
      }
    }
  }

  private func handleError(_ error: Error) {
    vibrate(.error)
    let errorEvent = log(error)
    let mappedError = invitationErrorMapper(error)
    state = .error(mappedError, errorCode: errorEvent.displayCode)
  }

  private func handleProximityEvent(_ event: ProximityEngagementEvent) throws {
    switch event {
    case .qrCode(let qrCode):
      state = .qrCode(qrCode)
    case .request(let context):
      destination = .external(.presentation(context))
    }
  }
}
