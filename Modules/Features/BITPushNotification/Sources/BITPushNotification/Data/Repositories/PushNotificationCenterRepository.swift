import Spyable
import UserNotifications

// MARK: - PushNotificationCenterRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol PushNotificationCenterRepositoryProtocol: Sendable {
  func notificationSettings() async -> UNNotificationSettings
  func requestAuthorization(options: UNAuthorizationOptions) async throws -> Bool
  func setBadgeCount(_ count: Int) async throws
}

// MARK: - UNUserNotificationCenter + PushNotificationCenterRepositoryProtocol

extension UNUserNotificationCenter: PushNotificationCenterRepositoryProtocol {}
