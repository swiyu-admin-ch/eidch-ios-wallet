import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - NonComplianceFormView

struct NonComplianceFormView: View {

  // MARK: Lifecycle

  init(reportType: NonComplianceReportType, subject: NonComplianceReportSubject) {
    _viewModel = State(initialValue: Container.shared.nonComplianceFormViewModel((reportType, subject)))
  }

  // MARK: Internal

  var body: some View {
    Content(
      state: viewModel.state,
      sensitiveDataWarning: viewModel.sensitiveDataWarning,
      description: $viewModel.description,
      reference: $viewModel.reference,
      email: $viewModel.email,
      eventAction: { event in await viewModel.send(event) })
      .navigationBar(.secondaryScroll, scrollEdgeAppearance: .secondary)
      .navigate(to: $viewModel.destination)
      .navigationTitle(viewModel.title)
      .navigationBarTitleDisplayMode(.inline)
      .navigationCheckpoint(NonComplianceCheckpoints.form) { update in
        Task { await viewModel.send(.updateForm(update)) }
      }
      .closeButtonToolbar {
        navigator.returnToCheckpointSafely(NonComplianceCheckpoints.reportSubmitted, value: false)
      }
      .onChange(of: viewModel.state) { _, state in
        guard state == .final else { return }
        navigator.returnToCheckpointSafely(NonComplianceCheckpoints.reportSubmitted, value: true)
      }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
  @State private var viewModel: NonComplianceFormViewModel
}

// MARK: NonComplianceFormView.Content

extension NonComplianceFormView {
  fileprivate struct Content: View {

    // MARK: Lifecycle

    init(
      state: NonComplianceFormViewState,
      sensitiveDataWarning: String? = nil,
      description: Binding<String>,
      reference: Binding<String>,
      email: Binding<String>,
      eventAction: @escaping (NonComplianceFormViewModel.Event) async -> Void = { _ in })
    {
      self.state = state
      self.sensitiveDataWarning = sensitiveDataWarning
      _description = description
      _reference = reference
      _email = email
      self.eventAction = eventAction
    }

    // MARK: Internal

    var body: some View {
      ZStack(alignment: .top) {
        ThemingAssets.Background.secondary.swiftUIColor
          .frame(maxWidth: .infinity)
          .ignoresSafeArea()
        content
          .landscapeMaxWidth()
      }
    }

    // MARK: Private

    @Binding private var description: String
    @Binding private var reference: String
    @Binding private var email: String

    @Environment(\.navigator) private var navigator
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private let state: NonComplianceFormViewState
    private let sensitiveDataWarning: String?
    private let eventAction: (NonComplianceFormViewModel.Event) async -> Void

    @ViewBuilder
    private var content: some View {
      switch state {
      case .result(let result):
        resultContent(result)
      case .final:
        EmptyView()
      }
    }

    private func resultContent(_ result: NonComplianceFormViewState.Result) -> some View {
      Form {
        actorView(actorImage: result.actorImage, actorName: result.actorName)
        if let sensitiveDataWarning {
          Section {
            CalloutView(text: sensitiveDataWarning)
              .listRowInsets(EdgeInsets())
              .listRowBackground(Color.clear)
          }
        }
        formFields(result)
      }
      .landscapeMaxWidth()
      .scrollContentBackground(.hidden)
      .safeAreaInset(edge: .bottom) {
        button(isEnabled: result.isSendingEnabled)
      }
    }

    private func formFields(_ result: NonComplianceFormViewState.Result) -> some View {
      Section {
        textEntryCell(field: .description, value: $description, validation: result.validations[.description])
        textEntryCell(field: .reference, value: $reference, validation: result.validations[.reference])

        NonComplianceFormCell(
          viewModel: NonComplianceFormCellViewModel(
            field: .email,
            value: $email,
            validation: result.validations[.email]))
      } header: {
        Text(L10n.tkNonComplianceReportFormReportSectionTitle)
          .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
          .font(.custom.title2Emphasized)
          .accessibilityAddTraits(.isHeader)
      } footer: {
        Text(L10n.tkNonComplianceReportFormContactFooter)
      }
      .textCase(nil)
    }

    private func textEntryCell(field: NonComplianceFormField, value: Binding<String>, validation: NonComplianceFormFieldValidation?) -> some View {
      Button {
        navigator.navigate(to: NonComplianceInternalDestinations.textEntry(field: field, value: value.wrappedValue))
      } label: {
        NonComplianceFormCell(
          viewModel: NonComplianceFormCellViewModel(
            field: field,
            value: value,
            validation: validation))
      }
    }

    private func actorView(actorImage: Data?, actorName: String?) -> some View {
      Section {
        HStack(alignment: dynamicTypeSize.isAccessibilitySize ? .top : .center, spacing: .x4) {
          NormalizedLogoCircular(actorImage)
            .accessibilityHidden(true)
          Text(actorName ?? L10n.tkErrorNotregisteredTitle)
            .font(.custom.body)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundColor(ThemingAssets.Label.primary.swiftUIColor)
            .multilineTextAlignment(.leading)
            .accessibilityLabel(Text(actorName ?? L10n.tkErrorNotregisteredTitle))
        }
      } footer: {
        Text(L10n.tkNonComplianceReportFormActorFooter)
      }
    }

    private func button(isEnabled: Bool) -> some View {
      ButtonSheet(colorConfig: .secondary) {
        AsyncButton {
          await eventAction(.sendReport)
        } label: {
          Text(L10n.nonComplianceReportFormSendButton)
            .frame(maxWidth: .infinity)
        }
        .disabled(!isEnabled)
        .buttonStyle(.primary)
        .controlSize(.large)
      }
    }
  }
}

#if DEBUG
#Preview {
  NonComplianceFormView.Content(
    state: .Mock.resultValid,
    description: .constant("description"),
    reference: .constant("https://example.ch"),
    email: .constant("email@example.com"))
}
#endif
