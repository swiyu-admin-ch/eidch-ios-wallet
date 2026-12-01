import BITL10n
import SwiftUI

// MARK: - Notification Dismissal with External Keyboard

extension View {
  func externalKeyboardDismissActions(dismissAction: (() -> Void)?, separatorLeadingInset: CGFloat) -> some View {
    modifier(
      KeyboardDismissModifier(dismissAction: dismissAction, separatorLeadingInset: separatorLeadingInset))
  }
}

// MARK: - KeyboardDismissModifier

private struct KeyboardDismissModifier: ViewModifier {

  // MARK: Internal

  let dismissAction: (() -> Void)?
  let separatorLeadingInset: CGFloat

  func body(content: Content) -> some View {
    if let dismissAction {
      content
        .externalKeyboardShortcut(.keyboardDeleteOrBackspace, .keyboardEscape) {
          isConfirmationAlertPresented = true
        }
        .alert(
          L10n.tkEidRequestNotificationCloseAlertTitle,
          isPresented: $isConfirmationAlertPresented,
          actions: {
            alertActions(dismiss: dismissAction)
          },
          message: {
            Text(L10n.tkEidRequestNotificationCloseAlertMessage)
          })
        .alignmentGuide(.listRowSeparatorLeading) { _ in
          separatorLeadingInset
        }
    } else {
      content
    }
  }

  // MARK: Private

  @State private var isConfirmationAlertPresented = false

  @ViewBuilder
  private func alertActions(dismiss: @escaping () -> Void) -> some View {
    Button(role: .cancel) {
      isConfirmationAlertPresented = false
    } label: {
      Text(L10n.tkGlobalCancel)
    }

    Button(role: .destructive) {
      dismiss()
    } label: {
      Text(L10n.tkGlobalClose)
    }
  }
}
