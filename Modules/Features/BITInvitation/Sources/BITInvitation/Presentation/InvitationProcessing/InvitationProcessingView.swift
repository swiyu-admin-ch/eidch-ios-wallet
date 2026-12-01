import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - InvitationProcessingView

struct InvitationProcessingView: View {

  // MARK: Lifecycle

  init(url: URL, origin: InvitationOrigin) {
    _viewModel = State(wrappedValue: Container.shared.invitationProcessingViewModel((url, origin)))
  }

  // MARK: Internal

  @State var viewModel: InvitationProcessingViewModel

  var body: some View {
    content
      .navigate(to: $viewModel.destination)
      .navigationReturnToCheckpoint(trigger: $viewModel.isBackToScannerTriggered, checkpoint: InvitationCheckpoints.scanner)
      .navigationDismiss(trigger: $viewModel.isNavigationCloseTriggered)
      .navigationReturnToCheckpoint(trigger: $viewModel.isDeferredCredentialSaved, checkpoint: Checkpoints.home, value: HomeCheckpointsState.acceptCredential)
      .task {
        await viewModel.onAppear()
      }
      .bluetoothPermission(
        trigger: viewModel.bluetoothPermissionStatus != nil && viewModel.bluetoothPermissionStatus != .authorized,
        onCancel: { viewModel.close() })
      { state in
        Task { await viewModel.onBluetoothPermissionChange(state) }
      }
      .onDisappear { viewModel.cancelProcessing() }
  }

  // MARK: Private

  @ViewBuilder
  private var content: some View {
    if let error = viewModel.error, !presentsErrorPage(error) {
      errorView(error)
    } else {
      LoadingView(
        primary: L10n.invitationProcessingTitle,
        secondary: L10n.invitationProcessingBody,
        action: LoadingView.Action(action: { viewModel.close() }, buttonText: L10n.tkGlobalCancel),
        progressViewStyle: .infinite)
    }
  }

}

// MARK: - Components

extension InvitationProcessingView {

  @ViewBuilder
  private func errorView(_ error: Error) -> some View {
    let invitationError = error as? InvitationError ?? .invalidQRCode()
    VStack(spacing: .x1) {
      Spacer()

      if let icon = invitationError.icon, let primaryText = invitationError.primaryText, let secondaryText = invitationError.secondaryText {
        icon
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 56, height: 56)
          .accessibilityHidden(true)

        Text(primaryText)
          .font(.custom.title)
          .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
          .multilineTextAlignment(.center)
          .accessibilitySortPriority(AccessibilityPriority.x1.rawValue)

        Text(secondaryText)
          .font(.custom.body)
          .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
          .multilineTextAlignment(.center)
          .accessibilitySortPriority(AccessibilityPriority.x2.rawValue)
      }

      if let errorCode = viewModel.errorCode {
        Text(errorCode)
          .font(.custom.footnote)
          .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
          .multilineTextAlignment(.center)
          .accessibilitySortPriority(AccessibilityPriority.x3.rawValue)
      }

      Spacer()

      Button(L10n.tkGlobalClose) {
        viewModel.close()
      }
      .padding(.bottom, .x6)
      .controlSize(.large)
      .buttonStyle(.primary)
      .accessibilitySortPriority(AccessibilityPriority.x4.rawValue)
    }
    .padding(.horizontal, .x6)
    .frame(maxWidth: .infinity)
    .background(ThemingAssets.Background.secondary.swiftUIColor)
  }

  private func presentsErrorPage(_ error: Error) -> Bool {
    guard let invitationError = error as? InvitationError else {
      return false
    }

    return invitationError.errorDataset != nil
  }

}
