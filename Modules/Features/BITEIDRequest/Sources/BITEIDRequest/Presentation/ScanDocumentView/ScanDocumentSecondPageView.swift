import BITL10n
import BITTheming
import SwiftUI

struct ScanDocumentSecondPageView: View {

  // MARK: Lifecycle

  init(action: @escaping (Void) -> Void) {
    self.action = action
  }

  // MARK: Internal

  var body: some View {
    InformationView2(
      lottie: Lotties.scanDocBack,
      contents: [
        .title(L10n.tkEidRequestScanDocumentSecondPageIdCardPrimary),
        .body(L10n.tkEidRequestScanDocumentSecondPageIdCardSecondary),
      ],
      actions: [
        .primary(L10n.tkGlobalContinue) { navigator in
          navigator.dismiss()
          action(())
        },
      ])
      .toolbar(.visible)
  }

  // MARK: Private

  private var action: (Void) -> Void

}
