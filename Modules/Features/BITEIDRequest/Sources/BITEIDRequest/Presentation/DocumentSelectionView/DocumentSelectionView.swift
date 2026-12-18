import BITL10n
import BITTheming
import FactoryKit
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - DocumentSelectionView

struct DocumentSelectionView: View {

  // MARK: Lifecycle

  init(residenceStatus: ResidenceStatus) {
    self.residenceStatus = residenceStatus
    _viewModel = State(initialValue: Container.shared.documentSelectionViewModel())
  }

  // MARK: Internal

  var body: some View {
    List {
      Section {
        HeaderCell(
          image: Assets.idCard.swiftUIImage,
          title: L10n.eidRequestDocumentSelectionTitle,
          bodyText: L10n.eidRequestDocumentSelectionBody)
      }

      switch residenceStatus {
      case .swissCitizen: swissDocumentSections
      case .residencePermit: residencePermitSection
      }

      #if DEBUG
      Section {
        DocumentSelectionCell(image: Image(systemName: "person.text.rectangle"), name: "Mock MRZ data") {
          viewModel.mrzMockData()
        }
      } header: {
        SectionTitle("Tests")
      }
      #endif
    }
    .defaultEidRequestToolbar()
    .navigate(to: $viewModel.destination)
    .navigationTitle(screenTitle)
  }

  // MARK: Private

  @State private var viewModel: DocumentSelectionViewModel

  private let residenceStatus: ResidenceStatus

  private var screenTitle: String {
    switch residenceStatus {
    case .swissCitizen: L10n.eidRequestDocumentSelectionSwitzerlandScreenTitle
    case .residencePermit: L10n.eidRequestDocumentSelectionResidentScreenTitle
    }
  }

  @ViewBuilder private var swissDocumentSections: some View {
    Section {
      DocumentSelectionCell(
        image: Assets.passport.swiftUIImage,
        name: L10n.eidRequestDocumentSelectionPassportCellTitle,
        note: L10n.eidRequestDocumentSelectionPassportCellBody,
        isRecommended: true)
      {
        viewModel.didSelect(.passport)
      }
    }

    Section {
      DocumentSelectionCell(
        image: Assets.swissIDCard.swiftUIImage,
        name: L10n.eidRequestDocumentSelectionIdCardCellTitle,
        note: L10n.eidRequestDocumentSelectionIdCardCellBody)
      {
        viewModel.didSelect(.identityCard)
      }
    } header: {
      SectionTitle(L10n.eidRequestDocumentSelectionOtherSectionTitle)
    }
  }

  private var residencePermitSection: some View {
    Section {
      DocumentSelectionCell(image: Assets.foreignerEueftaPermit.swiftUIImage, name: L10n.eidRequestDocumentSelectionEuEftaCellTitle) {
        viewModel.didSelect(.euEftaResidentPermit)
      }

      DocumentSelectionCell(image: Assets.foreignerNonEueftaPermit.swiftUIImage, name: L10n.eidRequestDocumentSelectionNonEuEftaCellTitle) {
        viewModel.didSelect(.nonEuEftaResidentPermit)
      }

      DocumentSelectionCell(image: Assets.legitimationCard.swiftUIImage, name: L10n.eidRequestDocumentSelectionLegitimationCardCellTitle) {
        viewModel.didSelect(.legitimationCard)
      }
    } header: {
      SectionTitle(L10n.eidRequestDocumentSelectionPermitSectionTitle)
    }
  }

}

#Preview {
  NavigationStack {
    DocumentSelectionView(residenceStatus: .swissCitizen)
  }
}
