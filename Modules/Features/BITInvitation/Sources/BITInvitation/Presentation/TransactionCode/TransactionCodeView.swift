import BITCredential
import BITL10n
import BITOpenID
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - TransactionCodeView

struct TransactionCodeView: View {

  // MARK: Lifecycle

  init(context: CredentialIssuanceContext, transactionCode: TransactionCode, onCompletion: Callback<TransactionCodeResult>) {
    _viewModel = State(initialValue: Container.shared.transactionCodeViewModel((context, transactionCode, onCompletion)))
  }

  // MARK: Internal

  var body: some View {
    Form {
      Section {
        codeField
      } footer: {
        Text(viewModel.footer)
          .font(.custom.footnote)
          .multilineTextAlignment(.leading)
      }
      .textCase(nil)
    }
    .formStyle(.grouped)
    .scrollContentBackground(.hidden)
    .landscapeMaxWidth()
    .frame(maxWidth: .infinity)
    .background(ThemingAssets.Background.secondary.swiftUIColor)
    .navigationTitle(L10n.receiveTransactionCodeTitle)
    .navigationBarTitleDisplayMode(.inline)
    .safeAreaInset(edge: .bottom) {
      submitButton
    }
    .closeButtonToolbar {
      viewModel.close()
    }
    .navigationDismiss(trigger: $viewModel.isDismissTriggered)
    .disabled(viewModel.isSubmitting)
    .interactiveDismissDisabled(viewModel.isSubmitting)
    .loadingOverlay(
      isPresented: viewModel.isSubmitting,
      accessibility: .voiceOver())
    .onAppear {
      isCodeFieldFocused = true
    }
    .onDisappear {
      viewModel.onDisappear()
    }
    .onChange(of: viewModel.errorMessage) { _, errorMessage in
      guard let errorMessage else { return }
      var announcement = AttributedString(errorMessage)
      announcement.accessibilitySpeechAnnouncementPriority = .high
      AccessibilityNotification.Announcement(announcement).post()
      isCodeFieldFocused = true
    }
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case submitButton
  }

  @FocusState private var isCodeFieldFocused: Bool
  @State private var viewModel: TransactionCodeViewModel

  private var codeField: some View {
    CodeField(
      L10n.receiveTransactionCodePlaceholder,
      text: Binding(
        get: { viewModel.code },
        set: { viewModel.onCodeChange($0) }),
      errorMessage: viewModel.errorMessage,
      accessibilityLabel: L10n.receiveTransactionCodeTitle,
      keyboardType: viewModel.transactionCode.inputMode == .numeric ? .numberPad : .default,
      maxLength: viewModel.transactionCode.length,
      isFocused: $isCodeFieldFocused)
      .submitLabel(.continue)
      .onSubmit(submit)
  }

  private var submitButton: some View {
    ButtonSheet(colorConfig: .secondary) {
      Button(action: submit) {
        Text(L10n.tkGlobalContinue)
          .frame(maxWidth: .infinity)
      }
      .disabled(!viewModel.isSubmissionAllowed)
      .buttonStyle(.primary)
      .controlSize(.large)
      .accessibilityIdentifier(AccessibilityIdentifier.submitButton.rawValue)
    }
  }

  private func submit() {
    Task {
      await viewModel.submit()
    }
  }
}
