import BITL10n
import BITTheming
import SwiftUI

// MARK: - NoticeListView

public struct NoticeListView: View {

  // MARK: Lifecycle

  public init(_ notices: [Notice], onShowDetails: @escaping (Notice) -> Void, onDismiss: @escaping (Notice) -> Void) {
    self.notices = notices
    self.onShowDetails = onShowDetails
    self.onDismiss = onDismiss
  }

  // MARK: Public

  public var body: some View {
    Section {
      ForEach(notices) { notice in
        NotificationView(
          icon: Assets.info.swiftUIImage,
          iconWidth: ThemingAssets.information.image.size.width,
          title: notice.title,
          content: notice.body,
          notificationType: .complete(
            label: L10n.tkHomeAnnouncementMoreInfoButton,
            action: { onShowDetails(notice) },
            style: .tertiary,
            dismissAction: { onDismiss(notice) }))
      }
    }
  }

  // MARK: Private

  private let notices: [Notice]
  private let onShowDetails: (Notice) -> Void
  private let onDismiss: (Notice) -> Void
}
