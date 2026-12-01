import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - NonComplianceReportTypeSelectionView

struct NonComplianceReportTypeSelectionView: View {

  // MARK: Lifecycle

  init(subject: NonComplianceReportSubject) {
    _viewModel = State(initialValue: Container.shared.nonComplianceReportTypeSelectionViewModel(subject))
  }

  // MARK: Internal

  var body: some View {
    ZStack(alignment: .top) {
      ThemingAssets.Background.secondary.swiftUIColor
        .frame(maxWidth: .infinity)
        .ignoresSafeArea()
      content
    }
    .navigationBar(.secondaryScroll, scrollEdgeAppearance: .secondary)
    .navigationTitle(L10n.tkNonComplianceListTitle)
    .navigationBarTitleDisplayMode(.inline)
    .navigationBarBackButtonHidden()
    .closeButtonToolbar {
      viewModel.close(navigator)
    }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
  @State private var viewModel: NonComplianceReportTypeSelectionViewModel

  private var content: some View {
    List {
      introSection
      reportTypeSection
    }
    .landscapeMaxWidth()
    .scrollContentBackground(.hidden)
  }

  private var introSection: some View {
    Section {
      VStack(alignment: .leading, spacing: .x2) {
        HeaderCell(
          image: Assets.reportFlag.swiftUIImage,
          title: L10n.nonComplianceReportIntroTitle,
          bodyText: L10n.nonComplianceReportIntroBody)
        if let url = URL(string: L10n.tkNonComplianceReportInfoMoreInformationLinkValue) {
          leadingLink(to: url, label: L10n.tkNonComplianceReportInfoMoreInformationLinkText)
        }
      }
      if let url = URL(string: L10n.nonComplianceReportIntroPrivacyStatementLinkValue) {
        leadingLink(to: url, label: L10n.nonComplianceReportIntroPrivacyStatementLinkText)
      }
    }
  }

  private var reportTypeSection: some View {
    Section {
      ForEach(viewModel.rows) { row in
        NavigationLink(to: row.destination) {
          TextCell(title: row.title, subtitle: row.subtitle)
        }
      }
    } footer: {
      Text(L10n.tkNonComplianceListFooter)
    }
  }

  private func leadingLink(to url: URL, label: String) -> some View {
    CustomLink(to: url, label: label)
      .frame(maxWidth: .infinity, alignment: .leading)
  }
}
