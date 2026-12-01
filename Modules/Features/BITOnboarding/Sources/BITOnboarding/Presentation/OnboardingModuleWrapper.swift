import SwiftUI

// MARK: - OnboardingModuleWrapper

public struct OnboardingModuleWrapper: View {

  // MARK: Lifecycle

  public init(onFinish: @escaping () -> Void) {
    self.onFinish = onFinish
  }

  // MARK: Public

  public var body: some View {
    OnboardingModule(onFinish: onFinish)
  }

  // MARK: Private

  private let onFinish: () -> Void
}
