import BITL10n
import BITSwiyuSharedKMP
import BITTheming
import FactoryKit
import SwiftUI

// MARK: - PasswordMeter

struct PasswordMeter: View {

  // MARK: Lifecycle

  init(password: String) {
    self.password = password
  }

  // MARK: Internal

  var body: some View {
    VStack(alignment: .leading, spacing: .x1) {
      Text(value)
        .font(.custom.footnote)
        .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
      ProgressView(value: progress)
        .progressViewStyle(.linear)
        .tint(color)
        .animation(.easeInOut(duration: 0.3), value: strength)
        .accessibilityHidden(true)
    }
    .padding(.x3)
    .onChange(of: password, initial: true) { _, newValue in
      let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
      guard !trimmed.isEmpty else {
        return strength = nil
      }

      let newStrength = evaluator.evaluate(password: newValue)
      guard newStrength != strength else {
        return
      }

      strength = newStrength
      UIAccessibility.post(notification: .announcement, argument: value)
    }
  }

  // MARK: Private

  @State private var strength: PasswordStrength?

  private let password: String
  private let evaluator = PasswordEvaluator()

  private var color: Color? {
    switch strength {
    case .weak: .red
    case .moderate: .yellow
    case .strong: .green
    case .none: nil
    }
  }

  private var value: String {
    switch strength {
    case .weak: L10n.passwordMeterStrengthWeak
    case .moderate: L10n.passwordMeterStrengthModerate
    case .strong: L10n.passwordMeterStrengthStrong
    case .none: L10n.passwordMeterStrengthEmpty
    }
  }

  private var progress: Double {
    switch strength {
    case .weak: 1.0 / 3.0
    case .moderate: 2.0 / 3.0
    case .strong: 1.0
    case .none: 0
    }
  }
}

#if DEBUG
#Preview {
  PasswordMeter(password: "password")
}
#endif
