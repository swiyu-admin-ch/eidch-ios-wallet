import BITL10n
import BITTheming
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - NoticeView

struct NoticeView: View {

  // MARK: Lifecycle

  init(notice: Notice) {
    self.notice = notice
  }

  // MARK: Internal

  var body: some View {
    InformationView(
      image: image,
      backgroundColor: ThemingAssets.Background.secondary.swiftUIColor,
      content: {
        DefaultInformationContentView(
          primary: notice.detailTitle,
          secondary: notice.detailBody)
      },
      footer: {
        DefaultInformationFooterView(
          primaryButtonLabel: L10n.tkHomeAnnouncementCloseButton,
          primaryButtonAction: { navigator.dismiss() })
      })
      .toolbar(.visible, for: .navigationBar)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
  @Environment(\.colorScheme) private var colorScheme

  private let notice: Notice

  private var image: Image {
    let data = colorScheme == .dark
      ? (notice.iconDark ?? notice.icon)
      : notice.icon
    return Image(data: data) ?? ThemingAssets.unknownIcon.swiftUIImage
  }
}
