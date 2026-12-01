import BITEIDRequestShared
import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - OnSiteProcessView

struct OnSiteProcessView: View {

  // MARK: Lifecycle

  init(documentSelection: DocumentSelection) {
    _viewModel = State(initialValue: Container.shared.onSiteProcessViewModel(documentSelection))
  }

  // MARK: Internal

  var body: some View {
    List {
      Section {
        HeaderCell(
          image: Assets.persons.swiftUIImage,
          title: L10n.eidRequestOnSiteProcessInfoCardCellTitle,
          bodyText: L10n.eidRequestOnSiteProcessInfoCardCellBody)
      }

      Section {
        VStack(alignment: .leading, spacing: 0) {
          ForEach(Step.allCases, id: \.self) { step in
            OnSiteProcessStepCell(
              icon: step.icon,
              iconColor: step.iconColor,
              iconBackground: step.iconBackground,
              title: step.title,
              detail: step.detail,
              isLast: step == Step.allCases.last)
          }
        }
      } header: {
        SectionTitle(L10n.eidRequestOnSiteProcessHowItWorksSectionTitle)
      }
    }
    .safeAreaInset(edge: .bottom) {
      ButtonSheet {
        VStack(spacing: .x2) {
          openRequestFormButton

          if viewModel.isPassportBypassEnabled {
            secondaryButton(L10n.eidRequestOnSiteProcessUsePassportButton, identifier: .usePassportButton) {
              viewModel.continueWithPassport()
            }
          }

          secondaryButton(L10n.eidRequestNoChipDocumentResidentPermitSkipButton, identifier: .notNowButton) {
            navigator.dismiss()
          }
        }
      }
    }
    .defaultEidRequestToolbar()
    .navigate(to: $viewModel.destination)
    .navigationTitle(L10n.eidRequestOnSiteProcessTitle)
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case openRequestFormButton
    case usePassportButton
    case notNowButton
  }

  private enum Step: CaseIterable {
    case fillForm
    case bookAppointment
    case visitOffice
    case receiveEid

    // MARK: Internal

    var icon: Image {
      switch self {
      case .bookAppointment,
           .fillForm: Assets.phone.swiftUIImage
      case .visitOffice: Assets.office.swiftUIImage
      case .receiveEid: Assets.tick.swiftUIImage
      }
    }

    var iconColor: Color {
      switch self {
      case .bookAppointment,
           .fillForm: ThemingAssets.Brand.Bright.navyBlueLabel.swiftUIColor
      case .visitOffice: ThemingAssets.Component.Pill.brightPurpleLabel.swiftUIColor
      case .receiveEid: ThemingAssets.Brand.Bright.firGreenLabel.swiftUIColor
      }
    }

    var iconBackground: Color {
      switch self {
      case .bookAppointment,
           .fillForm: ThemingAssets.Brand.Bright.navyBlue.swiftUIColor
      case .visitOffice: ThemingAssets.Component.Pill.brightPurple.swiftUIColor
      case .receiveEid: ThemingAssets.Brand.Bright.firGreen.swiftUIColor
      }
    }

    var title: String {
      switch self {
      case .fillForm: L10n.eidRequestOnSiteProcessFillFormCellTitle
      case .bookAppointment: L10n.eidRequestOnSiteProcessBookAppointmentCellTitle
      case .visitOffice: L10n.eidRequestOnSiteProcessVisitOfficeCellTitle
      case .receiveEid: L10n.eidRequestOnSiteProcessReceiveEidCellTitle
      }
    }

    var detail: String? {
      switch self {
      case .fillForm: L10n.eidRequestOnSiteProcessFillFormCellBody
      case .bookAppointment: L10n.eidRequestOnSiteProcessBookAppointmentCellBody
      case .visitOffice: L10n.eidRequestOnSiteProcessVisitOfficeCellBody
      case .receiveEid: nil
      }
    }
  }

  @State private var viewModel: OnSiteProcessViewModel
  @Environment(\.openURL) private var openURL
  @Environment(\.navigator) private var navigator

  private var openRequestFormButton: some View {
    Button {
      openOnsiteRequest()
    } label: {
      Label(L10n.eidRequestOnSiteProcessOnSiteRequestButton, systemImage: "arrow.up.right")
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity)
    }
    .buttonStyle(.primary)
    .controlSize(.large)
    .accessibilityHint(L10n.tkGlobalExternalLinkHint)
    .accessibilityIdentifier(AccessibilityIdentifier.openRequestFormButton.rawValue)
  }

  private func secondaryButton(_ title: String, identifier: AccessibilityIdentifier, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Text(title)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity)
    }
    .buttonStyle(.secondary)
    .controlSize(.large)
    .accessibilityIdentifier(identifier.rawValue)
  }

  private func openOnsiteRequest() {
    guard let url = URL(string: L10n.eidRequestOnSiteProcessOnSiteRequestLinkValue) else { return }
    openURL(url)
  }
}

#Preview {
  NavigationStack {
    OnSiteProcessView(documentSelection: .euEftaResidentPermit)
  }
}

#Preview("Passport bypass") {
  NavigationStack {
    OnSiteProcessView(documentSelection: .identityCard)
  }
}
