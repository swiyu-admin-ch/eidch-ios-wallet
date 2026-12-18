import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI
import UIKit

struct PresentationErrorView: View {

  // MARK: Lifecycle

  init(dataset: ErrorDataset, context: AuthorizationRequestContext?) {
    _viewModel = State(wrappedValue: Container.shared.presentationErrorViewModel((dataset, context)))
  }

  // MARK: Internal

  var body: some View {
    ErrorView(
      dataset: viewModel.dataset,
      onClose: {
        Task { await close() }
        return false
      })
      .safeAreaInset(edge: .bottom) {
        ButtonSheet {
          InformationButton(L10n.tkGlobalContinue) { await close() }
            .buttonStyle(.primary)
        }
        .disabled(viewModel.isDeclining)
      }
      .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @State private var viewModel: PresentationErrorViewModel

  private func close() async {
    guard !viewModel.isDeclining else { return }

    await viewModel.decline()

    if viewModel.destination != nil {
      return
    }

    guard let redirectUri = viewModel.redirectUri else {
      navigator.dismiss()
      return
    }

    UIApplication.shared.open(redirectUri) { _ in
      navigator.dismiss()
    }
  }
}
