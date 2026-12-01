import BITCore
import FactoryKit
import Foundation

// MARK: - NoDevicePinCodeDelegate

@MainActor
public protocol NoDevicePinCodeDelegate: AnyObject {
  func didCompleteNoDevicePinCode()
}

// MARK: - NoDevicePinCodeViewModel

@MainActor
public class NoDevicePinCodeViewModel: ViewModel {

  // MARK: Lifecycle

  public init(router: NoDevicePinCodeRouterRoutes) {
    self.router = router
    super.init()

    configureObservers()
  }

  // MARK: Public

  public weak var delegate: NoDevicePinCodeDelegate?

  // MARK: Internal

  func openSettings() {
    router.externalSettings()
  }

  // MARK: Private

  private let router: NoDevicePinCodeRouterRoutes
  @Injected(\.hasDevicePinUseCase) private var hasDevicePinUseCase: HasDevicePinUseCaseProtocol

  private func configureObservers() {
    NotificationCenter.default.addObserver(forName: .willEnterForeground, object: nil, queue: .main) { [weak self] _ in
      Task { @MainActor [weak self] in
        guard let self, hasDevicePinUseCase() else { return }
        router.close(onComplete: nil)
        delegate?.didCompleteNoDevicePinCode()
      }
    }
  }

}
