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
    ZStack {
      Color.clear
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedCorner(radius: .x6, corners: [.topLeft, .topRight]))
        .ignoresSafeArea(edges: .bottom)

      switch viewModel.state {
      case .loading:
        LoadingView(
          primary: L10n.tkLoaderInitializationPrimary,
          secondary: L10n.tkLoaderInitializationSecondary,
          action: LoadingView.Action(
            action: {
              coordinator.cleanup()
              navigator.dismiss()
            },
            buttonText: L10n.tkGlobalCancel))
          .transition(.opacity)
      case .ready:
        nfcScanView
      }
    }
    .onAppear {
      viewModel.checkInitializationState()
    }
    .navigate(to: $viewModel.destination)
    .navigationBarBackButtonHidden()
    .defaultEidRequestToolbar()
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @InjectedObservable(\.nfcScanViewModel) private var viewModel: NFCScanViewModel
  @Injected(\.eidRequestFlowCoordinator) private var coordinator: EIDRequestFlowCoordinatorProtocol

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

}

// MARK: - Loading state

extension NFCScanView {
  private var lottie: LottieView? {
    switch viewModel.identityType {
    case .passport: Lotties.readPassNfc
    case .foreignerPermit,
         .identityCard: nil
    }
  }

  private var instructions: [String] {
    switch viewModel.identityType {
    case .passport: [L10n.eidRequestNfcScanPassportHoldBody] + commonInstructions
    case .identityCard: [L10n.eidRequestNfcScanSwissIdHoldBody] + commonInstructions
    case .foreignerPermit: [L10n.eidRequestNfcScanResidentPermitHoldBody] + commonInstructions
    }
  }

  private var contents: [InformationView2.ContentType] {
    let textContents: [InformationView2.ContentType] = [
      .title(viewModel.title, identifier: "primaryText"),
      .anyView { ScanInstructionsView(instructions) },
      .body(L10n.eidRequestNfcScanTroubleshootingTitle),
      .anyView { ScanInstructionsView(troubleshootingInstructions) },
    ]
    guard let lottie else {
      return textContents
    }
    let hero = InformationView2.ContentType.heroCard {
      lottie
        .frame(minWidth: imageMinWidth, maxWidth: imageMaxWidth, minHeight: imageMinHeight, maxHeight: imageMaxHeight)
    }
    return [hero] + textContents
  }

  private var nfcScanView: some View {
    InformationView2(
      contents: contents,
      actions: [
        .primaryAsync(L10n.tkEidRequestNfcScanPrimaryButton, identifier: "primaryButton") { _ in
          await viewModel.startNFCScan()
        },
      ])
  }
}

#Preview {
  NFCScanView()
}
