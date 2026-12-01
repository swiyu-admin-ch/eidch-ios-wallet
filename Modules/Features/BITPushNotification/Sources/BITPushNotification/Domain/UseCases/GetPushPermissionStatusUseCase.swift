import FactoryKit
import Foundation
import Spyable
import UserNotifications

// MARK: - GetPushPermissionStatusUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetPushPermissionStatusUseCaseProtocol: Sendable {
  func callAsFunction() async -> UNAuthorizationStatus
}

// MARK: - GetPushPermissionStatusUseCase

struct GetPushPermissionStatusUseCase: GetPushPermissionStatusUseCaseProtocol {
  func callAsFunction() async -> UNAuthorizationStatus {
    await pushNotificationCenterRepository.notificationSettings().authorizationStatus
  }

  @Injected(\.pushNotificationCenterRepository) private var pushNotificationCenterRepository: PushNotificationCenterRepositoryProtocol
}
