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
      Section {
        HeaderCell(image: Assets.chip.swiftUIImage, title: L10n.eidRequestNfcLogoInfoInfoCardCellTitle, bodyText: L10n.eidRequestNfcLogoInfoInfoCardCellBody)

        viewModel.image.swiftUIImage
          .resizable()
          .scaledToFill()
          .clipShape(.rect(cornerRadius: .x3))
          .accessibilityLabel(L10n.eidRequestNfcLogoInfoInfoCardImageAlt)
          .accessibilityRemoveTraits(.isImage)
      } footer: {
        Text(L10n.eidRequestNfcLogoInfoInfoCardNote)
          .font(.custom.footnote)
      }
    }.safeAreaInset(edge: .bottom) {
      ButtonSheet {
        VStack(spacing: .x2) {
          Button(action: { viewModel.confirm() }) {
            Text(L10n.eidRequestNfcLogoInfoPositiveButton)
              .multilineTextAlignment(.leading)
              .frame(maxWidth: .infinity)
          }
          .buttonStyle(.primary)
          .controlSize(.large)

          Button(action: { viewModel.deny() }) {
            Text(L10n.eidRequestNfcLogoInfoNegativeButton)
              .multilineTextAlignment(.leading)
              .frame(maxWidth: .infinity)
          }
          .buttonStyle(.secondary)
          .controlSize(.large)
        }
      }
    }
    .navigationTitle(L10n.eidRequestNfcLogoInfoTitle)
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
