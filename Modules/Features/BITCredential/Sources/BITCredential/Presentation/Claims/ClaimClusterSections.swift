import BITCredentialShared
import BITL10n
import BITTheming
import SwiftUI

// MARK: - ClaimClusterSections

public struct ClaimClusterSections: View {

  // MARK: Lifecycle

  public init(_ clusters: [CredentialClaimCluster]) {
    self.clusters = clusters
  }

  // MARK: Public

  public var body: some View {
    ForEach(clusters, id: \.id) { cluster in
      SectionView(title: cluster.displays.findDisplayWithFallback()?.name) {
        ClaimRows(cluster: cluster, isSensitive: cluster.isSensitive)
      }
      .groupedRowBackground()
    }
  }

  // MARK: Private

  private let clusters: [CredentialClaimCluster]
}

// MARK: - ClaimRows

private struct ClaimRows: View {

  let cluster: CredentialClaimCluster
  let isSensitive: Bool

  var body: some View {
    let items = cluster.items
    ForEach(items.indices, id: \.self) { index in
      let item = items[index]
      if let claim = item as? CredentialClaim {
        ClaimRow(claim, isSensitive: isSensitive, showClaimKey: !cluster.isSimpleArray)
      } else if let child = item as? CredentialClaimCluster {
        if let title = child.displays.findDisplayWithFallback()?.name {
          Text(title)
            .font(.custom.headline)
            .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
            .accessibilityAddTraits(.isHeader)
            .frame(maxWidth: .infinity, alignment: .leading)
            .listRowSeparator(.hidden, edges: index == 0 ? .all : .bottom)
        }
        Self(cluster: child, isSensitive: isSensitive || cluster.isSensitive)
      }
    }
  }
}

// MARK: - ClaimRow

private struct ClaimRow: View {

  // MARK: Lifecycle

  init(_ claim: CredentialClaim, isSensitive: Bool, showClaimKey: Bool) {
    viewModel = CredentialClaimViewModel(claim, isSensitive: isSensitive)
    self.showClaimKey = showClaimKey
  }

  // MARK: Internal

  var body: some View {
    if let imageData = viewModel.imageData {
      KeyValueCustomCell(key: viewModel.nameLabel, showClaimKey: showClaimKey, trailingContent: { sensitiveBadge }) {
        Image(data: imageData)?
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(maxWidth: 118, maxHeight: 160, alignment: .leading)
          .clipShape(.rect(cornerRadius: 7))
          .padding(.vertical, .x2)
      }
    } else {
      KeyValueCell(key: viewModel.nameLabel, value: viewModel.valueLabel, showClaimKey: showClaimKey) {
        sensitiveBadge
      }
      .accessibilityLabel(viewModel.accessibilityValueLabel)
    }
  }

  // MARK: Private

  private let viewModel: CredentialClaimViewModel
  private let showClaimKey: Bool

  @ViewBuilder
  private var sensitiveBadge: some View {
    if viewModel.isSensitive {
      Badge(label: L10n.tkGlobalSensitiveData)
        .badgeType(.filled(.sensitive))
        .accessibilityLabel(L10n.tkGlobalSensitiveDataAlt)
    }
  }
}
