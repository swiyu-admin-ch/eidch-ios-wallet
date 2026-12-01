import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

// MARK: - BackButtonToCheckpointModifier

private struct BackButtonToCheckpointModifier: ViewModifier {

  // MARK: Internal

  let checkpoint: NavigationCheckpoint<Void>

  func body(content: Content) -> some View {
    content
      .navigationBarBackButtonHidden()
      .toolbar {
        ToolbarItem(placement: .topBarLeading) {
          Button(action: { navigator.returnToCheckpoint(checkpoint) }) {
            Image(systemName: "chevron.backward")
              .fontWeight(.semibold)
          }
          .contentShape(.accessibility, Circle().inset(by: -.x3))
          .accessibilityLabel(Text(L10n.tkGlobalBack))
        }
      }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
}

extension View {
  func backButton(returningTo checkpoint: NavigationCheckpoint<Void>) -> some View {
    modifier(BackButtonToCheckpointModifier(checkpoint: checkpoint))
  }
}
