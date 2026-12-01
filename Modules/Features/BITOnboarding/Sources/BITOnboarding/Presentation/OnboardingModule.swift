import NavigatorUI
import SwiftUI

// MARK: - OnboardingModule

struct OnboardingModule: View {

  // MARK: Lifecycle

  init(onFinish: @escaping () -> Void) {
    self.onFinish = onFinish
  }

  // MARK: Internal

  var body: some View {
    ManagedNavigationStack {
      OnboardingDestinations.welcomeIntroduction
        .onNavigationReceive { (event: OnboardingEvent) in
          switch event {
          case .finished:
            onFinish()
          }
          return .cancel
        }
    }
  }

  // MARK: Private

  private let onFinish: () -> Void
}
