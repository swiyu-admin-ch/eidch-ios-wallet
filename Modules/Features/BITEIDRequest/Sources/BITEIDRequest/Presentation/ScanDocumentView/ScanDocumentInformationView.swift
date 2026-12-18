import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - NFCHelpView

struct ScanDocumentInformationView: View {

  // MARK: Lifecycle

  init(isBackEnabled: Bool = false) {
    self.isBackEnabled = isBackEnabled
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(lottie: lottie)
    } content: {
      InformationTitle(L10n.eidRequestDocScanTitle)
      ScanInstructionsView(instructions)
    } actions: {
      InformationButton(L10n.eidRequestDocScanButton) {
        navigator.navigate(to: EIDRequestDestinations.scanDocument)
      }
    }
    .navigationDestination(EIDRequestDestinations.self)
    .navigationCheckpoint(EIDRequestCheckpoints.scanDocumentInformation)
    .navigationBarTitleDisplayMode(.inline)
    .defaultEidRequestToolbar()
    .navigationBarBackButtonHidden(!isBackEnabled)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @ObservationIgnored @Injected(\.eidRequestContext) private var context

  private var isBackEnabled: Bool

  private let instructions = [
    L10n.eidRequestDocScanFlatSurfaceBody,
    L10n.eidRequestDocScanDirectLightBody,
    L10n.eidRequestDocScanReflectionsBody,
    L10n.eidRequestDocScanSteadyDeviceBody,
    L10n.eidRequestDocScanStartButtonBody,
  ]

  private var lottie: LottieView {
    guard case .passport = context.identityType else {
      return Lotties.scanDocFront
    }
    return Lotties.scanDocPass1
  }

}

#Preview {
  ScanDocumentInformationView()
}
