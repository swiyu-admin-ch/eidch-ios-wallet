import BITL10n
import BITTheming
import SwiftUI

// MARK: - RequestCaseNotificationView

struct RequestCaseNotificationView: View {

  // MARK: Lifecycle

  init(title: String, content: String, notificationType: NotificationView.NotificationType = .default) {
    self.title = title
    self.content = content
    self.notificationType = notificationType
  }

  // MARK: Internal

  var body: some View {
    NotificationView(icon: Assets.eidRequestCaseIcon.swiftUIImage, iconWidth: Assets.eidRequestCaseIcon.image.size.width, title: title, content: content, notificationType: notificationType)
  }

  private let title: String
  private let content: String
  private let notificationType: NotificationView.NotificationType
}
