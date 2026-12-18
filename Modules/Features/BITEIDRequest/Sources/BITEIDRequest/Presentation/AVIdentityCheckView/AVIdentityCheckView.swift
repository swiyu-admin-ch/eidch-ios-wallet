import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

struct AVIdentityCheckView: View {

  // MARK: Lifecycle

  init(caseId: String) {
    _viewModel = State(initialValue: Container.shared.avIdentityCheckViewModel(caseId))
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.idCheck.swiftUIImage)
    } content: {
      InformationTitle(L10n.tkEidRequestAutoVerificationIdentityCheckPrimary)
      InformationBody(L10n.tkEidRequestAutoVerificationIdentityCheckSecondary)
      Spacer().frame(height: .x4)
      InformationBody(
        L10n.tkEidRequestAutoVerificationIdentityCheckTertiaryTip,
        identifier: AccessibilityIdentifier.tertiaryTipText.rawValue)
        .emphasized()
      InformationCaption(L10n.tkEidRequestAutoVerificationIdentityCheckTertiary)
    } actions: {
      InformationButton(L10n.tkEidRequestAutoVerificationIdentityCheckButton, showsProgressView: false) {
        await viewModel.primaryAction()
      }
    }
    .onDisappear {
      viewModel.onDisappear()
    }
    .loadingOverlay(isPresented: viewModel.isLoading)
    .disabled(viewModel.isLoading)
    .navigationBarBackButtonHidden()
    .defaultEidRequestToolbar()
    .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case tertiaryTipText
  }

  @State private var viewModel: AVIdentityCheckViewModel
}

#Preview {
  AVIdentityCheckView(caseId: "caseId")
}
