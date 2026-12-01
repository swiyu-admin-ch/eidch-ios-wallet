import SwiftUI

extension View {
  public func skeleton(_ isActive: Bool) -> some View {
    ZStack {
      if isActive {
        redacted(reason: .placeholder)
          .transition(.opacity)
      } else {
        transition(.opacity)
      }
    }
    .animation(Animation.easeInOut(duration: 0.25), value: isActive)
  }
}
