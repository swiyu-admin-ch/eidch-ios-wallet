import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - WalletPairingView

struct WalletPairingView: View {

  // MARK: Lifecycle

  init(caseId: String) {
    _viewModel = State(initialValue: Container.shared.walletPairingViewModel(caseId))
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.walletPairing.swiftUIImage)
    } content: {
      InformationTitle(L10n.eidRequestWalletPairingTitle, identifier: "primaryText")
      InformationBody(L10n.eidRequestWalletPairingBody, identifier: "secondaryText")
      InformationCaption(L10n.eidRequestWalletPairingNote, identifier: "tertiaryText")
    } actions: {
      InformationButton(L10n.eidRequestWalletPairingAddThisDeviceOnlyButton) {
        await viewModel.primaryAction()
      }
      InformationButton(L10n.eidRequestWalletPairingAddMultipleDevicesButton, identifier: InformationButton.secondaryButton) {
        await viewModel.secondaryAction()
      }
      .buttonStyle(.secondary)
      .disabled(viewModel.isPairing)
    }
    .navigationBarBackButtonHidden()
    .defaultEidRequestToolbar()
    .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @State private var viewModel: WalletPairingViewModel
}

#Preview {
  WalletPairingView(caseId: "caseId")
}
