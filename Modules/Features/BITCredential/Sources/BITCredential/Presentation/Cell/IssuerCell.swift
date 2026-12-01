import BITCredentialShared
import BITL10n
import BITTheming
import SwiftUI

struct IssuerCell: View {

  // MARK: Lifecycle

  init(issuer: CredentialIssuerDisplay) {
    self.issuer = issuer
  }

  // MARK: Internal

  var body: some View {
    HStack(alignment: .center, spacing: .x3) {
      if !dynamicTypeSize.isAccessibilitySize {
        NormalizedLogoCircular(issuer.image)
          .controlSize(.mini)
      }
      Text(issuer.name ?? L10n.tkErrorNotregisteredTitle)
        .font(.custom.body)
        .foregroundColor(ThemingAssets.Label.primary.swiftUIColor)
        .accessibilityLabel(issuer.name ?? L10n.tkErrorNotregisteredTitle)
        .multilineTextAlignment(.leading)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  // MARK: Private

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  private let issuer: CredentialIssuerDisplay
}
