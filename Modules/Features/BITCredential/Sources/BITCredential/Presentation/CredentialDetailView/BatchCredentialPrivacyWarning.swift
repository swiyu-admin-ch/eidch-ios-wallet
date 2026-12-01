import BITL10n
import BITTheming
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - BatchCredentialPrivacyWarning

struct BatchCredentialPrivacyWarning: View {

  // MARK: Lifecycle

  init(credentialId: UUID) {
    self.credentialId = credentialId
  }

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case batchPrivacyWarning
    case batchPrivacyWarningButton
  }

  var body: some View {
    VStack(alignment: .leading, spacing: .x4) {
      header {
        Image(systemName: "exclamationmark.triangle")
          .foregroundStyle(ThemingAssets.Component.Callout.Alert.symbol.swiftUIColor)
          .accessibilityHidden(true)

        VStack(alignment: .leading, spacing: 0) {
          Text(L10n.tkDisplaybatchPrivacyWarningTitle)
            .font(.custom.bodyEmphasized)
            .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)

          Text(L10n.tkDisplaybatchPrivacyWarningBody)
            .font(.custom.body)
            .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
            .multilineTextAlignment(.leading)
        }
      }

      Button(action: {
        navigator.navigate(to: CredentialDestinations.issuanceType(credentialId))
      }) {
        Text(L10n.tkDisplaybatchPrivacyWarningButton)
          .frame(maxWidth: .infinity)
      }
      .buttonStyle(.primary)
      .accessibilityIdentifier(AccessibilityIdentifier.batchPrivacyWarningButton.rawValue)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.x4)
    .background(ThemingAssets.Background.groupedRow.swiftUIColor)
    .clipShape(RoundedRectangle(cornerRadius: .x5))
    .contentShape(.accessibility, .rect(cornerRadius: .x5))
    .accessibilityElement(children: .combine)
    .accessibilityIdentifier(AccessibilityIdentifier.batchPrivacyWarning.rawValue)
  }

  // MARK: Private

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @Environment(\.navigator) private var navigator

  private let credentialId: UUID

  @ViewBuilder
  private func header(@ViewBuilder content: () -> some View) -> some View {
    if dynamicTypeSize.isAccessibilitySize {
      VStack(alignment: .leading, spacing: .x2, content: content)
    } else {
      HStack(alignment: .top, spacing: .x2, content: content)
    }
  }
}
