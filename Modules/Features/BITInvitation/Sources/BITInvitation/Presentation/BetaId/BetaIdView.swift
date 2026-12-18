import BITL10n
import BITTheming
import SwiftUI

struct BetaIdView: View {

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.betaId.swiftUIImage, background: .color(ThemingAssets.Background.secondary.swiftUIColor))
    } content: {
      InformationTitle(L10n.getBetaIdTitle)
      InformationBody(L10n.getBetaIdBody)
    } actions: {
      InformationButton(L10n.getBetaIdButton, action: openBetaIdLink)
    }
    .closeButtonToolbar { dismiss() }
  }

  // MARK: Private

  @Environment(\.dismiss) private var dismiss

  private func openBetaIdLink() {
    if let url = URL(string: L10n.tkGlobalBetaidUrl) {
      UIApplication.shared.open(url)
    }
  }

}

#Preview {
  BetaIdView()
}
