import NavigatorUI
import SwiftUI

extension View {
  public func navigationDismiss(trigger: Binding<Bool>, sending state: HomeCheckpointsState) -> some View {
    modifier(NavigationDismissSendingModifier(trigger: trigger, state: state))
  }
}

// MARK: - NavigationDismissSendingModifier

private struct NavigationDismissSendingModifier: ViewModifier {
  @Binding var trigger: Bool
  let state: HomeCheckpointsState
  @Environment(\.navigator) private var navigator

  func body(content: Content) -> some View {
    content
      .onChange(of: trigger) { _, newValue in
        guard newValue else { return }
        trigger = false
        navigator.dismiss(sending: state)
      }
  }
}
