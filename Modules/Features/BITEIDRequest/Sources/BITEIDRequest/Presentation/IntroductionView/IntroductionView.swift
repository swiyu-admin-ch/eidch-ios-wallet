import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

struct IntroductionView: View {

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.card.swiftUIImage)
    } content: {
      InformationTitle(L10n.eidRequestIntroTitle)
      InformationBody(L10n.eidRequestIntroBody)
      InformationCaption(L10n.eidRequestIntroNote)
    } actions: {
      InformationButton(L10n.eidRequestIntroStartButton) {
        navigator.navigate(to: EIDRequestDestinations.residenceStatusSelection)
      }
      InformationButton(L10n.eidRequestIntroLaterButton, identifier: InformationButton.secondaryButton) {
        navigator.dismiss()
      }
      .buttonStyle(.secondary)
    }
    .navigationBarBackButtonHidden()
    .defaultEidRequestToolbar()
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
}

#Preview {
  IntroductionView()
}
