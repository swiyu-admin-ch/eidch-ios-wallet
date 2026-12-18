import SwiftUI

// MARK: - AsyncButton

@MainActor
public struct AsyncButton<Label: View>: View {

  // MARK: Lifecycle

  public init(
    action: @escaping () async -> Void,
    showsProgressView: Bool = true,
    @ViewBuilder label: @escaping () -> Label)
  {
    self.action = action
    self.showsProgressView = showsProgressView
    self.label = label
  }

  // MARK: Public

  public var body: some View {
    Button(
      action: {
        guard !isRunning else { return }
        isRunning = true

        Task {
          await action()
          isRunning = false
        }
      },
      label: {
        HStack {
          if isRunning, showsProgressView {
            ProgressView()
              .controlSize(.regular)
          } else {
            label()
          }
        }
        .frame(maxWidth: .infinity)
      })
      .disabled(isRunning)
  }

  // MARK: Internal

  var action: () async -> Void
  var showsProgressView = true

  @ViewBuilder var label: () -> Label

  // MARK: Private

  @State private var isRunning = false

}
