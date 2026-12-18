import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

struct AVWelcomeView: View {

  // MARK: Lifecycle

  init(caseId: String) {
    self.caseId = caseId
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.hand.swiftUIImage)
    } content: {
      InformationTitle(L10n.eidRequestAutoVerificationIntroTitle)
      InformationBody(L10n.eidRequestAutoVerificationIntroBody)
      Spacer().frame(height: .x4)
      InformationBody(L10n.eidRequestAutoVerificationIntroTipTitle)
        .emphasized()
      InformationCaption(L10n.eidRequestAutoVerificationIntroTipBody)
    } actions: {
      InformationButton(L10n.eidRequestAutoVerificationIntroButton) {
        navigator.push(EIDRequestDestinations.walletPairing(caseId: caseId))
      }
    }
    .defaultEidRequestToolbar()
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  private let caseId: String
}

#Preview {
  AVWelcomeView(caseId: "caseId")
}
