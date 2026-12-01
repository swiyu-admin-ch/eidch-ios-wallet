import BITCredential
import BITCredentialShared
import BITL10n
import BITTheming
import FactoryKit
import SwiftUI

// MARK: - CredentialSummaryWidget

struct CredentialSummaryWidget: View {

  // MARK: Lifecycle

  init(credential: VerifiableCredentialViewModel, claimBadges: [ClaimBadgeViewModel], claimInformationAction: @escaping (Bool, String) -> Void) {
    self.credential = credential
    self.claimBadges = claimBadges
    self.claimInformationAction = claimInformationAction
  }

  // MARK: Internal

  var body: some View {
    VStack(alignment: .leading, spacing: .x2) {
      VerifiableCredentialCell(credential)
      badges
        .padding(.horizontal, .x4)
    }
    .padding(.top, .x1)
    .padding(.bottom, .x2)
    .accessibilityElement(children: .contain)
  }

  // MARK: Private

  private let credential: VerifiableCredentialViewModel
  private let claimBadges: [ClaimBadgeViewModel]
  private let claimInformationAction: (Bool, String) -> Void

  private var badges: some View {
    FlowLayout(verticalSpacing: .x3, horizontalSpacing: .x2) {
      ForEach(claimBadges) { badge in
        Button {
          claimInformationAction(badge.isSensitive, badge.name)
        } label: {
          SensitiveDataBadge(isSensitive: badge.isSensitive, claimName: badge.name)
        }
        .buttonStyle(.plain)
      }
    }
    .accessibilityElement(children: .contain)
  }
}

#if DEBUG
#Preview {
  List {
    SectionView {
      CredentialSummaryWidget(
        credential: VerifiableCredentialViewModel(credential: .Mock.sample),
        claimBadges: [
          ClaimBadgeViewModel(name: "Test", isSensitive: true),
          ClaimBadgeViewModel(name: "Another", isSensitive: false),
          ClaimBadgeViewModel(name: "Longer name that is a bit annoying", isSensitive: false),
        ]) { _, _ in }
        .listRowInsets(EdgeInsets())
    }
    .groupedRowBackground()
  }
  .scrollContentBackground(.hidden)
  .background(ThemingAssets.Background.secondary.swiftUIColor)
}
#endif
