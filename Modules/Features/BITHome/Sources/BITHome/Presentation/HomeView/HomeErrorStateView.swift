import BITCore
import BITL10n
import BITTheming
import SwiftUI

// MARK: - HomeErrorStateView

struct HomeErrorStateView: View {

  // MARK: Lifecycle

  init(_ errorEvent: AppErrorEvent, onRetry: @escaping () async -> Void) {
    self.errorEvent = errorEvent
    self.onRetry = onRetry
  }

  // MARK: Internal

  var body: some View {
    VStack {
      Spacer()
      emptyStateView
      Spacer()
    }
    .applyScrollViewIfNeeded(.vertical)
  }

  // MARK: Private

  private let errorEvent: AppErrorEvent
  private let onRetry: () async -> Void

  private var emptyStateView: some View {
    EmptyStateView(.errorEvent(errorEvent)) { Text(L10n.tkHomeHomescreenEmptyStateButton) } action: { await onRetry() }
      .padding(.horizontal, .x6)
  }
}
