import BITL10n
import BITTheming
import SwiftUI

// MARK: - PinCodeSubmitButtonModifier

struct PinCodeSubmitButtonModifier: ViewModifier {

  // MARK: Internal

  let isEnabled: Bool
  let accessibilityIdentifier: String
  let action: () -> Void

  func body(content: Content) -> some View {
    content
      .safeAreaInset(edge: .bottom) {
        if !orientation.isLandscape {
          button
            .buttonStyle(.primary)
            .controlSize(.large)
            .padding(.x4)
        }
      }
      .toolbar {
        if orientation.isLandscape {
          ToolbarItem(placement: .navigationBarTrailing) {
            button
          }
        }
      }
  }

  // MARK: Private

  @Orientation private var orientation

  private var button: some View {
    Button(action: action) {
      Text(L10n.tkGlobalContinue)
        .frame(maxWidth: .infinity)
    }
    .disabled(!isEnabled)
    .accessibilityIdentifier(accessibilityIdentifier)
  }
}

extension View {
  func pinCodeSubmitButton(isEnabled: Bool, accessibilityIdentifier: String, action: @escaping () -> Void) -> some View {
    modifier(PinCodeSubmitButtonModifier(isEnabled: isEnabled, accessibilityIdentifier: accessibilityIdentifier, action: action))
  }
}
