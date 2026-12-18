import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - LegalRepresentantConsentView

struct LegalRepresentantConsentView: View {

  // MARK: Lifecycle

  init(caseId: String) {
    _viewModel = State(initialValue: Container.shared.legalRepresentantConsentViewModel(caseId))
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.check.swiftUIImage)
    } content: {
      InformationTitle(L10n.tkEidRequestGuardianSelectionPrimary)
      InformationBody(L10n.tkEidRequestGuardianSelectionSecondary)
    } actions: {
      InformationButton(L10n.tkEidRequestGuardianSelectionButtonObtainConsent, identifier: InformationButton.secondaryButton) {
        viewModel.obtainConsent()
      }
      .buttonStyle(.secondary)
      InformationButton(L10n.tkEidRequestGuardianSelectionButtonContinueAsGuardian, identifier: InformationButton.secondaryButton) {
        viewModel.continueAsParent()
      }
      .buttonStyle(.secondary)
    }
    .navigationBarBackButtonHidden()
    .defaultEidRequestToolbar()
    .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @State private var viewModel: LegalRepresentantConsentViewModel
}

#Preview {
  LegalRepresentantConsentView(caseId: "caseId")
}
