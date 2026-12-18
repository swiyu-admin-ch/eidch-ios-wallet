import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - SetupView

struct SetupView: View {

  // MARK: Internal

  var body: some View {
    LoadingView(
      primary: L10n.eidRequestAttestationTitle,
      secondary: L10n.eidRequestAttestationBody,
      action: LoadingView.Action(
        action: { viewModel.cancelInitialization(navigator) },
        buttonText: L10n.tkGlobalCancel),
      progressViewStyle: .infinite)
      .onDisappear {
        viewModel.onDisappear()
      }
      .navigate(to: $viewModel.destination)
      .task {
        await viewModel.fetchAttestations()
      }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @InjectedObservable(\.setupViewModel) private var viewModel: SetupViewModel
}

#Preview {
  SetupView()
}
