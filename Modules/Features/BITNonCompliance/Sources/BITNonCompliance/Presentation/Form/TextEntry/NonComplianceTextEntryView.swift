import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - NonComplianceTextEntryView

struct NonComplianceTextEntryView: View {

  // MARK: Lifecycle

  init(field: NonComplianceFormField, initialValue: String) {
    _viewModel = State(initialValue: Container.shared.nonComplianceTextEntryViewModel((field, initialValue)))
  }

  // MARK: Internal

  var body: some View {
    ZStack(alignment: .top) {
      ThemingAssets.Background.secondary.swiftUIColor
        .frame(maxWidth: .infinity)
        .ignoresSafeArea()
      inputField
        .landscapeMaxWidth()
    }
    .safeAreaInset(edge: .bottom) {
      button
    }
    .navigationBarBackButtonHidden()
    .navigationBarTitleDisplayMode(.inline)
    .navigationTitle(viewModel.title)
    .onAppear {
      focusField = true
      viewModel.announceHint()
    }
    .onChange(of: viewModel.validationAnnouncement) { _, announcement in
      guard let announcement else { return }
      announce(announcement)
    }
    .toolbar {
      ToolbarItem(placement: .topBarLeading) {
        Button(action: navigateBack) {
          Image(systemName: "chevron.backward")
        }
        .contentShape(.accessibility, Circle().inset(by: -.x3))
        .accessibilityLabel(Text(L10n.tkGlobalBack))
      }
      CloseButtonToolbar(action: {
        navigator.dismiss()
      })
    }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @FocusState private var focusField: Bool
  @State private var viewModel: NonComplianceTextEntryViewModel

  private var inputField: some View {
    Form {
      Section {
        VStack(alignment: .leading, spacing: .x1) {
          TextField(
            viewModel.placeholder,
            text: $viewModel.value,
            placeholderColor: ThemingAssets.Label.secondary.swiftUIColor,
            axis: .vertical)
            .focused($focusField)
            .font(.custom.body)
            .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
            .accessibilityLabel(Text(viewModel.titleAlt))
          hintText
        }
        .padding(.x4)
        .listRowInsets(EdgeInsets())
      }
    }
    .scrollContentBackground(.hidden)
  }

  private var hintText: some View {
    HStack(spacing: 0) {
      if let hint = viewModel.hint {
        Text(hint.message)
      }
      Spacer(minLength: .x2)
      if let maxLength = viewModel.maximumLength {
        Text("\(viewModel.value.count)/\(maxLength)")
          .accessibilityLabel(L10n.tkNonComplianceReportFormDescriptionCharacterCountAlt(viewModel.value.count, maxLength))
      }
    }
    .font(.custom.caption1)
    .foregroundStyle(viewModel.hint?.color ?? ThemingAssets.Label.secondary.swiftUIColor)
  }

  private var button: some View {
    ButtonSheet(colorConfig: .secondary) {
      Button(action: navigateBack) {
        Text(L10n.tkNonComplianceReportFormDescriptionSaveButton)
          .frame(maxWidth: .infinity)
      }
      .disabled(!viewModel.isValid)
      .buttonStyle(.primary)
      .controlSize(.large)
    }
  }

  private func navigateBack() {
    navigator.returnToCheckpointSafely(NonComplianceCheckpoints.form, value: viewModel.checkpointUpdate)
  }

  private func announce(_ message: String) {
    var announcement = AttributedString(message)
    announcement.accessibilitySpeechAnnouncementPriority = .high
    AccessibilityNotification.Announcement(announcement).post()
  }
}

#if DEBUG
#Preview {
  NonComplianceTextEntryView(field: .description, initialValue: String(repeating: "Y", count: 10))
}
#endif
