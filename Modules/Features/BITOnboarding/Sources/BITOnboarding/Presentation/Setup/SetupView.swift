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
      primary: L10n.tkOnboardingSetupPrimary,
      secondary: L10n.tkOnboardingSetupSecondary)
      .onFirstAppear {
        Task {
          await viewModel.run()
        }
      }
      .navigationBarBackButtonHidden()
      .navigate(to: $viewModel.destination)
      .navigationCheckpoint(OnboardingCheckpoints.setup) {
        Task {
          await viewModel.restartSetup()
        }
      }
  }

  // MARK: Private

  @InjectedObservable(\.setupViewModel) private var viewModel: SetupViewModel
}

#Preview {
  SetupView()
}
