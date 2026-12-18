import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

struct BackupRecoveryKeyConfirmationView: View {

  // MARK: Internal

  var body: some View {
    inputForm
      .background(ThemingAssets.Background.system.swiftUIColor.ignoresSafeArea())
      .navigationTitle(L10n.tkBackupConfirmRecoveryKeyTitle)
      .navigationBarTitleDisplayMode(.inline)
      .closeButtonToolbar { navigator.dismiss() }
      .task {
        await viewModel.onAppear()
        try? await Task.sleep(for: .milliseconds(100))
        guard !Task.isCancelled else { return }
        isFocused = true
      }
      .onChange(of: viewModel.isConfirmed) { _, isConfirmed in
        guard isConfirmed else { return }
        isFocused = false
        navigator.navigate(to: BackupDestinations.creation(recoveryKey: viewModel.recoveryKeyInput))
      }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
  @FocusState private var isFocused: Bool

  @InjectedObservable(\.backupRecoveryKeyConfirmationViewModel) private var viewModel: BackupRecoveryKeyConfirmationViewModel

  private var inputForm: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: .x2) {
        recoveryKeyInput
        subtitle
      }
      .padding(.horizontal, .x4)
      .padding(.top, .x4)
      .frame(maxWidth: 635)
    }
    .safeAreaInset(edge: .bottom) {
      ButtonSheet(colorConfig: .secondary) {
        submitButton
      }
    }
  }

  private var recoveryKeyInput: some View {
    ProtectedView {
      TextField(L10n.tkBackupConfirmRecoveryKeyLabel, text: $viewModel.recoveryKeyInput)
        .font(.custom.body)
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
        .keyboardType(.asciiCapable)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .submitLabel(.done)
        .focused($isFocused)
        .onSubmit(viewModel.submit)
        .accessibilityLabel(L10n.tkBackupConfirmRecoveryKeyLabel)
        .frame(minHeight: 52)
        .padding(.horizontal, .x3)
        .background(ThemingAssets.Background.groupedRow.swiftUIColor)
        .clipShape(.rect(cornerRadius: 20))
    }
  }

  private var subtitle: some View {
    Text(viewModel.errorMessage ?? L10n.tkBackupConfirmRecoveryKeyBody)
      .font(.custom.footnote)
      .foregroundStyle(viewModel.errorMessage == nil ? ThemingAssets.Label.secondary.swiftUIColor : ThemingAssets.Brand.Core.swissRed.swiftUIColor)
      .padding(.horizontal, .x3)
  }

  private var submitButton: some View {
    Button(action: viewModel.submit) {
      Text(L10n.tkGlobalContinue)
        .frame(maxWidth: .infinity)
    }
    .buttonStyle(.primary)
    .controlSize(.large)
    .disabled(!viewModel.isSubmitEnabled)
    .frame(maxWidth: 635)
  }
}

#Preview {
  BackupRecoveryKeyConfirmationView()
}
