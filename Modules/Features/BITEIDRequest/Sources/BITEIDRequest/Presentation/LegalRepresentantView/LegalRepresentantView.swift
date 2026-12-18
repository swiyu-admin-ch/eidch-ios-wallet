import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

struct LegalRepresentantView: View {

  // MARK: Lifecycle

  init() {
    _viewModel = State(initialValue: Container.shared.legalRepresentantViewModel())
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.person.swiftUIImage)
    } content: {
      InformationTitle(L10n.eidRequestGuardianshipTitle)
      InformationBody(L10n.eidRequestGuardianshipBody)
    } actions: {
      InformationButton(L10n.eidRequestGuardianshipNoButton) {
        viewModel.action(false)
      }
      InformationButton(L10n.eidRequestGuardianshipYesButton, identifier: InformationButton.secondaryButton) {
        viewModel.action(true)
      }
      .buttonStyle(.secondary)
    }
    .navigationBarBackButtonHidden()
    .defaultEidRequestToolbar()
    .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @State private var viewModel: LegalRepresentantViewModel
}

#Preview {
  LegalRepresentantView()
}
