import BITL10n

@MainActor
public final class ClosedStateViewModel: ExpiredStateViewModel {

  override var notificationTitle: String {
    L10n.eidRequestNotificationClosedTitle(fullName)
  }

  override var notificationContent: String {
    L10n.eidRequestNotificationClosedBody
  }
}
