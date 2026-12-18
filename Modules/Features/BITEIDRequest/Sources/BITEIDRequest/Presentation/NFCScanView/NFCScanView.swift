import BITEIDRequestShared
import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - NFCScanView

struct NFCScanView: View {

  // MARK: Internal

  var body: some View {
    InformationView {
      if let lottie {
        InformationHero {
          lottie
            .frame(minWidth: imageMinWidth, maxWidth: imageMaxWidth, minHeight: imageMinHeight, maxHeight: imageMaxHeight)
        }
      }
    } content: {
      InformationTitle(viewModel.title)
      ScanInstructionsView(instructions)
      InformationBody(L10n.eidRequestNfcScanTroubleshootingTitle)
      ScanInstructionsView(troubleshootingInstructions)
    } actions: {
      InformationButton(L10n.tkEidRequestNfcScanPrimaryButton) {
        await viewModel.startNFCScan()
      }
    }
    .onDisappear {
      viewModel.onDisappear()
    }
    .navigate(to: $viewModel.destination)
    .navigationBarBackButtonHidden()
    .defaultEidRequestToolbar()
  }

  // MARK: Private

  @InjectedObservable(\.nfcScanViewModel) private var viewModel: NFCScanViewModel

  private let imageMinWidth: CGFloat = 80
  private let imageMaxWidth: CGFloat = 250
  private let imageMinHeight: CGFloat = 80
  private let imageMaxHeight: CGFloat = 250

  private let commonInstructions = [
    L10n.eidRequestNfcScanMoveSlowlyBody,
    L10n.eidRequestNfcScanKeepStillBody,
  ]

  private let troubleshootingInstructions = [
    L10n.eidRequestNfcScanAdjustPositionBody,
    L10n.eidRequestNfcScanRemoveCaseBody,
  ]

  private var instructions: [String] {
    switch viewModel.identityType {
    case .passport: [L10n.eidRequestNfcScanPassportHoldBody] + commonInstructions
    case .identityCard: [L10n.eidRequestNfcScanSwissIdHoldBody] + commonInstructions
    case .foreignerPermit: [L10n.eidRequestNfcScanResidentPermitHoldBody] + commonInstructions
    }
  }

}

// MARK: - Content

extension NFCScanView {
  private var lottie: LottieView? {
    switch viewModel.identityType {
    case .passport: Lotties.nfcReadPass
    case .foreignerPermit: Lotties.nfcReadPermit
    case .identityCard: Lotties.nfcReadId
    }
  }
}

#Preview {
  NFCScanView()
}
