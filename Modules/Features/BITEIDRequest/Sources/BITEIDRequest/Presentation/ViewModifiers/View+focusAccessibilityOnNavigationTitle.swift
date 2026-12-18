import SwiftUI

extension View {
  func focusAccessibilityOnNavigationTitle(_ title: String, when isActive: Bool = true) -> some View {
    modifier(FocusAccessibilityOnNavigationTitleModifier(title: title, isActive: isActive))
  }
}

// MARK: - FocusAccessibilityOnNavigationTitleModifier

private struct FocusAccessibilityOnNavigationTitleModifier: ViewModifier {

  // MARK: Internal

  let title: String
  let isActive: Bool

  func body(content: Content) -> some View {
    content
      .task(id: isActive ? title : nil) {
        await moveAccessibilityFocusToNavigationTitle()
      }
  }

  // MARK: Private

  private let transitionSettleDuration = Duration.milliseconds(600)

  private func moveAccessibilityFocusToNavigationTitle() async {
    guard isActive else { return }

    do {
      try await Task.sleep(for: transitionSettleDuration)
    } catch {
      return
    }

    AccessibilityNotification.ScreenChanged().post()
  }
}
