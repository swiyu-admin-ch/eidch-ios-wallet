import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - OnSiteProcessIntroductionView

struct OnSiteProcessIntroductionView: View {

  // MARK: Lifecycle

  init(documentSelection: DocumentSelection) {
    _viewModel = State(initialValue: Container.shared.onSiteProcessIntroductionViewModel(documentSelection))
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.persons.swiftUIImage)
    } content: {
      InformationTitle(L10n.eidRequestResidentOnSiteIntroTitle)
      InformationBody(L10n.eidRequestResidentOnSiteIntroBody)
    } actions: {
      InformationButton(L10n.eidRequestOnSiteButton) {
        viewModel.orderOnSite()
      }
    }
    .defaultEidRequestToolbar()
    .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @State private var viewModel: OnSiteProcessIntroductionViewModel

}
