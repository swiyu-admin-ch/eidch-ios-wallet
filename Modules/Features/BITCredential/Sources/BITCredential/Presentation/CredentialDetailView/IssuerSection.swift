import BITCredentialShared
import BITL10n
import BITTheming
import SwiftUI

struct IssuerSection: View {

  // MARK: Lifecycle

  init(issuer: CredentialIssuerDisplay, credentialId: UUID, isBatchPrivacyWarningVisible: Bool, title: String, issuanceDate: String) {
    self.issuer = issuer
    self.credentialId = credentialId
    self.isBatchPrivacyWarningVisible = isBatchPrivacyWarningVisible
    self.title = title
    self.issuanceDate = issuanceDate
  }

  // MARK: Internal

  var body: some View {
    IssuerCell(issuer: issuer)

    NavigationLink(to: CredentialDestinations.issuanceType(credentialId)) {
      KeyValueCell(key: L10n.tkCredentialIssuanceTypeTitle, value: title) {
        HStack(spacing: .x4) {
          if isBatchPrivacyWarningVisible {
            Image(systemName: "exclamationmark.triangle")
              .foregroundStyle(ThemingAssets.Component.Callout.Alert.symbol.swiftUIColor)
          }
        }
        .accessibilityHidden(true)
      }
    }

    KeyValueCell(key: L10n.credentialIssuanceDateCellTitle, value: issuanceDate)
  }

  // MARK: Private

  private let title: String
  private let credentialId: UUID
  private let issuanceDate: String
  private let issuer: CredentialIssuerDisplay
  private let isBatchPrivacyWarningVisible: Bool
}
