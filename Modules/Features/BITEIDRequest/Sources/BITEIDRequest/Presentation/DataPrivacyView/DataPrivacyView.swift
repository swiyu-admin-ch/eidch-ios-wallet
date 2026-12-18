import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

struct DataPrivacyView: View {

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.shield.swiftUIImage)
    } content: {
      InformationTitle(L10n.eidRequestDataPrivacyTitle)
      InformationBody(L10n.eidRequestDataPrivacyBody)
      InformationLink(L10n.eidRequestDataPrivacyLinkText) {
        openLink(L10n.eidRequestDataPrivacyLinkValue)
      }
    } actions: {
      InformationButton(L10n.eidRequestDataPrivacyButton) {
        navigator.navigate(to: EIDRequestDestinations.setupSDK)
      }
    }
    .defaultEidRequestToolbar()
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
  @Environment(\.openURL) private var openURL

  private func openLink(_ link: String) {
    guard let url = URL(string: link) else { return }
    openURL(url)
  }
}

#Preview {
  DataPrivacyView()
}
