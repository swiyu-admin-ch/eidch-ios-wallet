import BITL10n
import BITTheming
import Foundation
import NavigatorUI
import SwiftUI

struct WalletPairingOfferRejected: View {

  // MARK: Internal

  var onRetry: (Void) -> Void

  var body: some View
  {
    InformationView {
      InformationHero(image: Assets.walletPairing.swiftUIImage)
    } content: {
      InformationTitle(L10n.tkEidRequestWalletPairingOfferRejectedPrimary)
      InformationBody(L10n.tkEidRequestWalletPairingOfferRejectedSecondary)
      InformationLink(L10n.tkEidRequestWalletPairingOfferRejectedTertiary) {
        openLink(L10n.tkEidRequestWalletPairingOfferRejectedTertiaryLink)
      }
    } actions: {
      InformationButton(L10n.tkEidRequestWalletPairingOfferRejectedButtonPrimary) {
        onRetry(Void())
        navigator.returnToCheckpointSafely(EIDRequestCheckpoints.walletPairingOffer)
      }
    }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
  @Environment(\.openURL) private var openURL

  private func openLink(_ urlString: String) {
    guard let url = URL(string: urlString) else { return }
    openURL(url)
  }

}
