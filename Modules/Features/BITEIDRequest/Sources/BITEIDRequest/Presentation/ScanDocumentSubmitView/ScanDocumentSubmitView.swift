import BITL10n
import BITTheming
import FactoryKit
import SwiftUI

struct ScanDocumentSubmitView: View {

  // MARK: Lifecycle

  init(_ scanDocumentOutput: ScanDocumentOutput) {
    _viewModel = State(initialValue: Container.shared.scanDocumentSubmitViewModel(scanDocumentOutput))
  }

  // MARK: Internal

  var body: some View {
    List {
      SectionView {
        ScanResultListView(entries: viewModel.scanImages, buttonAction: viewModel.displayScanImageOverview)
      }
      .listRowInsets(EdgeInsets())
      .groupedRowBackground()
    }
    .contentMargins(.top, 0, for: .scrollContent)
    .scrollContentBackground(.hidden)
    .frame(maxWidth: 635)
    .frame(maxWidth: .infinity) // Needed to have background color as full screen
    .background(ThemingAssets.Background.secondary.swiftUIColor)
    .safeAreaInset(edge: .bottom) {
      VStack(spacing: .x4) {
        AsyncButton(action: viewModel.submit, label: {
          Text(L10n.tkGlobalContinue)
            .frame(maxWidth: .infinity)
        })
        .buttonStyle(.primary)
        .controlSize(.large)

        Button(action: {
          navigator.returnToCheckpointSafely(EIDRequestCheckpoints.scanDocumentInformation)
        }, label: {
          Text(L10n.eidRequestDocScanResultRetryButton)
            .frame(maxWidth: .infinity)
        })
        .buttonStyle(.secondary)
        .controlSize(.large)
      }
      .padding(.horizontal, .x4)
    }
    .defaultEidRequestToolbar()
    .navigate(to: $viewModel.destination)
    .navigationBarBackButtonHidden()
    .navigationTitle(L10n.eidRequestDocScanResultScreenTitle)
    .navigationBarTitleDisplayMode(.inline)
    .navigationBar(.default)
    .navigationDismiss(trigger: $viewModel.isNavigationCloseTriggered)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
  @State private var viewModel: ScanDocumentSubmitViewModel
}
