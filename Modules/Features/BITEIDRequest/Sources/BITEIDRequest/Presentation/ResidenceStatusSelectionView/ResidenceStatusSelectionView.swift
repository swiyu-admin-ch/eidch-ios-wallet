import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

// MARK: - ResidenceStatusSelectionView

struct ResidenceStatusSelectionView: View {

  // MARK: Internal

  var body: some View {
    List {
      Section {
        HeaderCell(
          image: Assets.idCard.swiftUIImage,
          title: L10n.eidRequestResidenceStatusSelectionInfoCardCellTitle,
          bodyText: L10n.eidRequestResidenceStatusSelectionInfoCardCellBody)
      }

      Section {
        residenceStatusCell(
          image: Assets.swissFlag.swiftUIImage,
          title: L10n.eidRequestResidenceStatusSelectionSwissCitizenCellTitle,
          bodyText: L10n.eidRequestResidenceStatusSelectionSwissCitizenCellBody,
          residenceStatus: .swissCitizen)
          .accessibilityIdentifier(AccessibilityIdentifier.swissCitizenCell.rawValue)

        residenceStatusCell(
          image: Assets.globe.swiftUIImage,
          title: L10n.eidRequestResidenceStatusSelectionResidencePermitCellTitle,
          bodyText: L10n.eidRequestResidenceStatusSelectionResidencePermitCellBody,
          residenceStatus: .residencePermit)
          .accessibilityIdentifier(AccessibilityIdentifier.residencePermitCell.rawValue)
      }
    }
    .defaultEidRequestToolbar()
    .navigationTitle(L10n.eidRequestDocumentSelectionTitle)
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case swissCitizenCell
    case residencePermitCell
  }

  @ScaledMetric(relativeTo: .body) private var imageSize = CGFloat.x10

  private func residenceStatusCell(image: Image, title: String, bodyText: String, residenceStatus: ResidenceStatus) -> some View {
    NavigationLink(to: EIDRequestDestinations.documentSelection(residenceStatus)) {
      HStack(spacing: .x4) {
        image
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: imageSize, height: imageSize)
          .accessibilityHidden(true)

        VStack(alignment: .leading, spacing: .x1) {
          Text(title)
            .font(.custom.body)
            .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)

          Text(bodyText)
            .font(.custom.footnote)
            .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
        }
        .multilineTextAlignment(.leading)
      }
    }
    .accessibilityElement(children: .combine)
  }
}
