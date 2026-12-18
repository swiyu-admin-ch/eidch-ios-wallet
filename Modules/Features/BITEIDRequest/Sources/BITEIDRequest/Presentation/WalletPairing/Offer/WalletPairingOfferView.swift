import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - WalletPairingOfferView

struct WalletPairingOfferView: View {

  // MARK: Lifecycle

  init(_ didPairWalletHandler: @escaping (Void) -> Void) {
    _viewModel = State(initialValue: Container.shared.walletPairingOfferViewModel(didPairWalletHandler))
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(isDecorative: false) { card }
    } content: {
      InformationTitle(L10n.eidRequestWalletPairingOverviewTitle)
      InformationBody(L10n.eidRequestWalletPairingOverviewBody)
    } actions: {
      if viewModel.walletPairingPollingManager.isPolling {
        pollingStatusView
      }
      InformationButton(L10n.tkGlobalClose, identifier: InformationButton.secondaryButton) {
        viewModel.close()
      }
      .buttonStyle(.secondary)
    }
    .background(ThemingAssets.Background.primary.swiftUIColor)
    .task {
      await viewModel.fetchPairingQRCode()
    }
    .toolbar(.visible)
    .defaultEidRequestToolbar(onClose: { viewModel.walletPairingPollingManager.stopPolling() })
    .navigate(to: $viewModel.destination)
    .navigationCheckpoint(EIDRequestCheckpoints.walletPairingOffer)
    .navigationDismiss(trigger: $viewModel.isNavigationCloseTriggered)
  }

  // MARK: Private

  @State private var viewModel: WalletPairingOfferViewModel

  private let qrCodeSize = 250.0
}

extension WalletPairingOfferView {

  private var card: some View {
    Card(background: .color(ThemingAssets.Background.secondary.swiftUIColor)) {
      switch viewModel.state {
      case .loading: loadingView
      case .error: errorView
      case .result: qrCodeView
      }
    }
    .disableAXResizing()
  }

  private var errorView: some View {
    VStack(spacing: .x6) {
      VStack {
        Assets.emergency.swiftUIImage
          .accessibilityHidden(true)
        Text(L10n.tkWalletPairingDevicePairingQRCodeFetchErrorBody)
          .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
          .font(.custom.body)
          .multilineTextAlignment(.center)
      }

      Button(L10n.tkWalletPairingDevicePairingQRCodeFetchErrorButton) {
        Task {
          await viewModel.fetchPairingQRCode()
        }
      }
      .buttonStyle(.bezeled)
    }
    .frame(maxWidth: qrCodeSize)
  }

  private var loadingView: some View {
    ProgressView()
      .controlSize(.large)
  }

  @ViewBuilder
  private var qrCodeView: some View {
    if case .result(let imageData) = viewModel.state {
      Image(data: imageData)?
        .resizable()
        .frame(width: qrCodeSize, height: qrCodeSize)
        .accessibilityLabel(L10n.eidRequestWalletPairingOverviewQrCodeAlt)
    }
  }

  private var pollingStatusView: some View {
    HStack {
      ProgressView()

      Text(L10n.eidRequestWalletPairingOverviewLoadingBody)
        .font(.custom.body)
        .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
        .multilineTextAlignment(.leading)
    }
    .frame(maxWidth: .infinity)
    .accessibilityElement(children: .combine)
  }
}

#Preview {
  WalletPairingOfferView({ _ in })
}
