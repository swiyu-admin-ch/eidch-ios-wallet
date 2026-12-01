import SwiftUI

struct ToastView: View {

  // MARK: Internal

  @Binding var toast: Toast?

  let config: Toast.Config

  var body: some View {
    VStack {
      if let toast {
        Text(toast.message)
          .font(.custom.footnote)
          .foregroundStyle(config.foregroundColor)
          .padding(.horizontal, .x3)
          .padding(.vertical, .x2)
          .background(config.backgroundColor)
          .clipShape(.capsule)
          .accessibilityHidden(true)
          .shadow(color: ThemingAssets.Brand.Core.black.swiftUIColor.opacity(0.1), radius: 6, x: 0, y: 2)
          .onTapGesture {
            if config.dismissOnTap {
              self.toast = nil
            }
          }
          .offset(y: dragOffset)
          .gesture(dragGesture)
          .transition(.move(edge: config.position.edge))
          .padding(config.position.edgeSet, config.verticalPadding)
          .onAppear {
            if let duration = config.duration {
              DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                self.toast = nil
              }
            }
          }
          .onDisappear {
            self.toast = nil
            lastToast = nil
          }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: config.position.alignment)
    .animation(.linear(duration: 0.15), value: toast)
    .onChange(of: toast) { _, newToast in
      if let newToast {
        lastToast = newToast
        annoucement(newToast.message)
      }
    }
  }

  // MARK: Private

  @State private var lastToast: Toast?
  @State private var dragOffset: CGFloat = 0

  private var dragGesture: some Gesture {
    DragGesture()
      .onChanged { value in
        dragOffset = config.position.edge == .top
          ? min(0, value.translation.height)
          : max(0, value.translation.height)
      }
      .onEnded { _ in
        if abs(dragOffset) > 40 {
          toast = nil
        }
        withAnimation(.spring) { dragOffset = 0 }
      }
  }

  private func annoucement(_ message: String) {
    var announcement = AttributedString(message)
    announcement.accessibilitySpeechAnnouncementPriority = .high
    AccessibilityNotification.Announcement(announcement).post()
  }
}
