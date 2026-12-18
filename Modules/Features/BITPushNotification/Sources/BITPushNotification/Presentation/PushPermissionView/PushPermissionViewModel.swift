import FactoryKit
import Observation
import UserNotifications

// MARK: - PushPermissionViewModel

@Observable @MainActor
final class PushPermissionViewModel {

  // MARK: Lifecycle

  init(onGrantedAction: @escaping () async -> Void, onErrorAction: @escaping (Error) -> Void) {
    self.onGrantedAction = onGrantedAction
    self.onErrorAction = onErrorAction
  }

  // MARK: Internal

  var isLoading = true
  var permissionStatus = UNAuthorizationStatus.notDetermined

  func refreshPermissionStatus() async {
    isLoading = true
    permissionStatus = await getPushPermissionStatusUseCase()
    isLoading = false
  }

  func requestPermission() async {
    do {
      if try await requestPushPermissionUseCase() {
        return await onGrantedAction()
      }

      await refreshPermissionStatus()
    } catch {
      onErrorAction(error)
    }
  }

  // MARK: Private

  private let onErrorAction: (Error) -> Void
  private let onGrantedAction: () async -> Void

  @ObservationIgnored @Injected(\.requestPushPermissionUseCase) private var requestPushPermissionUseCase: RequestPushPermissionUseCaseProtocol
  @ObservationIgnored @Injected(\.getPushPermissionStatusUseCase) private var getPushPermissionStatusUseCase: GetPushPermissionStatusUseCaseProtocol
}
