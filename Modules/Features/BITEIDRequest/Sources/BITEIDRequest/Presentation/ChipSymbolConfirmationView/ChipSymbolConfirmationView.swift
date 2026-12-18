import BITEIDRequestShared
import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - ChipSymbolConfirmationView

struct ChipSymbolConfirmationView: View {

  // MARK: Lifecycle

  init(documentSelection: DocumentSelection) {
    _viewModel = State(initialValue: Container.shared.chipSymbolConfirmationViewModel(documentSelection))
  }

  // MARK: Internal

  var body: some View {
    List {
      SectionView(footer: L10n.eidRequestNfcInfoNote) {
        HeaderCell(image: Assets.chip.swiftUIImage, title: L10n.eidRequestNfcInfoTitle, bodyText: L10n.eidRequestNfcInfoBody)

        viewModel.image.swiftUIImage
          .resizable()
          .scaledToFill()
          .clipShape(.rect(cornerRadius: .x3))
          .accessibilityLabel(L10n.eidRequestNfcInfoImageAlt)
          .accessibilityRemoveTraits(.isImage)
      }
    }.safeAreaInset(edge: .bottom) {
      ButtonSheet {
        VStack(spacing: .x2) {
          Button(action: viewModel.confirm) {
            Text(L10n.eidRequestNfcInfoYesButton)
              .multilineTextAlignment(.leading)
              .frame(maxWidth: .infinity)
          }
          .buttonStyle(.primary)
          .controlSize(.large)

          Button(action: viewModel.deny) {
            Text(L10n.eidRequestNfcInfoNoButton)
              .multilineTextAlignment(.leading)
              .frame(maxWidth: .infinity)
          }
          .buttonStyle(.secondary)
          .controlSize(.large)
        }
      }
    }
    .navigationTitle(L10n.eidRequestNfcInfoScreenTitle)
    .defaultEidRequestToolbar()
    .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @State private var viewModel: ChipSymbolConfirmationViewModel

}

#Preview {
  NavigationStack {
    ChipSymbolConfirmationView(documentSelection: .identityCard)
  }
}
