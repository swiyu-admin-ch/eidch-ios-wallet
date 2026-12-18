import BITL10n
import BITTheming
import FactoryKit
import SwiftUI

struct TimeoutView: View {

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.timer.swiftUIImage)
    } content: {
      InformationTitle(L10n.tkEidRequestTimeoutPrimary)
      InformationBody(L10n.tkEidRequestTimeoutSecondary)
    } actions: {
      InformationButton(L10n.tkEidRequestTimeoutButtonRestart, action: close)
    }
    .defaultEidRequestToolbar()
    .navigationBarBackButtonHidden()
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @Injected(\.eidRequestFlowCoordinator) private var coordinator

  private func close() {
    coordinator.cleanup()
    navigator.dismiss()
  }

}
