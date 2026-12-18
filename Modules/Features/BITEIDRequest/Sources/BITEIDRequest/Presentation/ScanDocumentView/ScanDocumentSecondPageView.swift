import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

struct ScanDocumentSecondPageView: View {

  // MARK: Lifecycle

  init(action: @escaping (Void) -> Void) {
    self.action = action
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(lottie: Lotties.scanDocBack)
    } content: {
      InformationTitle(L10n.tkEidRequestScanDocumentSecondPageIdCardPrimary)
      InformationBody(L10n.tkEidRequestScanDocumentSecondPageIdCardSecondary)
    } actions: {
      InformationButton(L10n.tkGlobalContinue) {
        navigator.dismiss()
        action(())
      }
    }
    .toolbar(.visible)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  private var action: (Void) -> Void

}
