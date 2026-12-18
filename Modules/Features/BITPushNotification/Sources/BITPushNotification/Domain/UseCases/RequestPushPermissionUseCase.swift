import BITCore
import FactoryKit
import Spyable
import UserNotifications

// MARK: - RequestPushPermissionUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol RequestPushPermissionUseCaseProtocol: Sendable {
  func callAsFunction() async throws -> Bool
}

// MARK: - RequestPushPermissionUseCase

struct RequestPushPermissionUseCase: RequestPushPermissionUseCaseProtocol {
  func callAsFunction() async throws -> Bool {
    defer {
      Task {
        try? await Task.sleep(for: .seconds(1))
        NotificationCenter.default.post(name: .permissionAlertFinished, object: nil)
      }
    }

    NotificationCenter.default.post(name: .permissionAlertPresented, object: nil)

    return try await pushNotificationCenterRepository.requestAuthorization(options: [.alert, .badge, .sound])
  }

  @Injected(\.pushNotificationCenterRepository) private var pushNotificationCenterRepository: PushNotificationCenterRepositoryProtocol
}
