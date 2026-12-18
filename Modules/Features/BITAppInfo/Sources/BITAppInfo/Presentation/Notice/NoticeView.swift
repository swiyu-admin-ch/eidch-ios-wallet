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
    InformationView {
      InformationHero(image: image)
    } content: {
      InformationTitle(notice.detailTitle)
      InformationBody(notice.detailBody)
    } actions: {
      InformationButton(L10n.tkHomeAnnouncementCloseButton) {
        navigator.dismiss()
      }
    }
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
