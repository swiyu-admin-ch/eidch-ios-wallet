import BITCredentialShared
import BITL10n
import BITTheming
import SwiftUI

// MARK: - DeferredCredentialDetailContent

struct DeferredCredentialDetailContent: View {

  // MARK: Lifecycle

  init(progressionState: DeferredCredential.ProgressionState, deleteAction: @escaping () -> Void) {
    self.progressionState = progressionState
    self.deleteAction = deleteAction
  }

  // MARK: Internal

  var body: some View {
    SectionView {
      Group {
        switch progressionState {
        case .inProgress:
          message(
            title: L10n.tkDeferredCredentialDetailsInProgressContentTitle,
            body: L10n.tkDeferredCredentialDetailsInProgressContentBody)
        case .invalid:
          invalidContent
        case .issuanceFailed,
             .walletError:
          message(
            title: L10n.tkDeferredCredentialDetailsIssuanceFailedContentTitle,
            body: L10n.tkDeferredCredentialDetailsIssuanceFailedContentBody)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .groupedRowBackground()
  }

  // MARK: Private

  private let progressionState: DeferredCredential.ProgressionState
  private let deleteAction: () -> Void

  private var invalidContent: some View {
    VStack(alignment: .leading) {
      message(
        title: L10n.tkDeferredCredentialDetailsInvalidContentTitle,
        body: L10n.tkDeferredCredentialDetailsInvalidContentBody)

      message(
        title: L10n.tkDeferredCredentialDetailsInvalidContentTitle2,
        body: L10n.tkDeferredCredentialDetailsInvalidContentBody2)
        .padding(.top, .x2)

      Button(action: deleteAction) {
        Text(L10n.tkDeferredCredentialDetailsInvalidButton)
          .multilineTextAlignment(.leading)
          .frame(maxWidth: .infinity)
      }
      .buttonStyle(.tertiary)
      .controlSize(.regular)
      .padding(.top, .x2)
      .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
  }

  private func message(title: String, body: String) -> some View {
    VStack(alignment: .leading) {
      Text(title)
        .font(.custom.bodyBold)
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
        .accessibilityAddTraits(.isHeader)
      Text(body)
        .font(.custom.body)
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}
