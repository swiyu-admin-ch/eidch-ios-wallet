import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - SwissPassportDocumentSectionView

struct SwissPassportDocumentSectionView: View {

  // MARK: Lifecycle

  init(documentSelection: DocumentSelection) {
    _viewModel = State(initialValue: Container.shared.swissPassportDocumentSectionViewModel(documentSelection))
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.passportDocument.swiftUIImage)
    } content: {
      InformationTitle(L10n.eidRequestPassportAlternativeTitle)
      InformationBody(L10n.eidRequestPassportAlternativeBody)
    } actions: {
      InformationButton(L10n.eidRequestUsePassportButton, identifier: "swissPassportButton") {
        viewModel.usePassport()
      }
      InformationButton(L10n.eidRequestOnSiteButton, identifier: "orderOnSiteButton") {
        viewModel.orderOnSite()
      }
      .buttonStyle(.secondary)
    }
    .defaultEidRequestToolbar()
    .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @State private var viewModel: SwissPassportDocumentSectionViewModel

}

#Preview {
  SwissPassportDocumentSectionView(documentSelection: .identityCard)
}
