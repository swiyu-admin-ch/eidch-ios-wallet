import BITAVWrapper
import BITL10n
import BITTheming
import FactoryKit
import SwiftUI

// MARK: - NFCScanResultView

struct NFCScanResultView: View {

  // MARK: Lifecycle

  init(packageResult: AVBeamPackageResult) {
    _viewModel = State(initialValue: Container.shared.nfcScanResultViewModel(packageResult))
  }

  // MARK: Internal

  var body: some View {
    VStack {
      switch viewModel.state {
      case .loading:
        ProgressView()
          .controlSize(.large)
      case .results(let entries):
        content(entries)
      case .error(let error):
        Text(error.localizedDescription)
      }
    }
    .background(ThemingAssets.Background.secondary.swiftUIColor)
    .task {
      await viewModel.fetchScanResult()
    }
    .safeAreaInset(edge: .bottom) {
      footer()
        .padding(.horizontal, .x4)
    }
    .defaultEidRequestToolbar()
    .navigate(to: $viewModel.destination)
    .navigationBarBackButtonHidden()
    .navigationTitle(L10n.tkEidRequestNfcScanResultTitle)
    .navigationBarTitleDisplayMode(.inline)
  }

  // MARK: Private

  @State private var viewModel: NFCScanResultViewModel

  private func content(_ entries: [ScanResultEntryType]) -> some View {
    List {
      SectionView {
        ScanResultListView(entries: entries, resizeImages: true)
      }
      .listRowInsets(EdgeInsets())
      .groupedRowBackground()
    }
    .contentMargins(.top, 0, for: .scrollContent)
    .scrollContentBackground(.hidden)
    .frame(maxWidth: 635)
    .frame(maxWidth: .infinity) // Needed to have background color as full screen
  }

  private func footer() -> some View {
    Button(action: viewModel.primaryAction, label: {
      Text(L10n.tkGlobalContinue)
        .frame(maxWidth: .infinity)
    })
    .accessibilitySortPriority(AccessibilityPriority.x5.rawValue)
    .buttonStyle(.primary)
    .controlSize(.large)
  }
}
