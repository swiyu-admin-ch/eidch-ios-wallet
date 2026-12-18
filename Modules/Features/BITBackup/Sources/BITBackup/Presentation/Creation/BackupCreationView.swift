import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

struct BackupCreationView: View {

  // MARK: Lifecycle

  init(recoveryKey: String) {
    _viewModel = State(initialValue: Container.shared.backupCreationViewModel(recoveryKey))
  }

  // MARK: Internal

  var body: some View {
    Group {
      switch viewModel.state {
      case .loading:
        loadingView
          .closeButtonToolbar { navigator.dismiss() }
      case .result(let url):
        BackupSaveView(backupURL: url, onDone: viewModel.finish)
      case .error(let dataset):
        ErrorView(dataset: dataset)
          .navigationTitle(L10n.tkBackupCreationTitle)
          .navigationBarTitleDisplayMode(.inline)
      }
    }
    .task { await viewModel.onAppear() }
    .navigationReturnToCheckpoint(
      trigger: $viewModel.shouldReturnToBackup,
      checkpoint: BackupCheckpoints.backup)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
  @State private var viewModel: BackupCreationViewModel

  private var loadingView: some View {
    VStack(spacing: .x4) {
      ProgressView()
        .controlSize(.large)
      Text(L10n.tkBackupCreationBody)
        .font(.custom.body)
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
        .multilineTextAlignment(.center)
    }
    .padding(.x4)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(ThemingAssets.Background.secondary.swiftUIColor.ignoresSafeArea())
    .navigationTitle(L10n.tkBackupCreationTitle)
    .navigationBarTitleDisplayMode(.inline)
  }
}

#Preview {
  BackupCreationView(recoveryKey: "")
}
