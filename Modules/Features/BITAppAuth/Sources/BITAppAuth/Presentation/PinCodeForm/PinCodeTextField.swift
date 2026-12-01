import BITTheming
import SwiftUI

// MARK: - PinCodeTextField

struct PinCodeTextField: View {

  // MARK: Lifecycle

  init(
    pinCode: Binding<String>,
    placeholder: String,
    accessibilityLabel: String,
    errorMessage: String? = nil,
    attempts: Int,
    showsStrengthMeter: Bool = false,
    onSubmit: @escaping () -> Void)
  {
    _pinCode = pinCode
    self.placeholder = placeholder
    self.accessibilityLabel = accessibilityLabel
    self.errorMessage = errorMessage
    self.attempts = attempts
    self.showsStrengthMeter = showsStrengthMeter
    self.onSubmit = onSubmit
  }

  // MARK: Internal

  var body: some View {
    VStack(spacing: 0) {
      SecureTextField(
        text: $pinCode,
        prompt: placeholder,
        tintColor: ThemingAssets.Label.secondary.color,
        onSubmit: onSubmit)
        .submitLabel(.done)
        .frame(height: 52)
        .padding(.horizontal, .x3)
        .focused($isFocused)
        .task {
          try? await Task.sleep(for: .milliseconds(100))
          guard !Task.isCancelled else { return }
          isFocused = true
        }
        .accessibilityLabel(accessibilityLabel)

      if let errorMessage {
        Text(errorMessage)
          .font(.custom.footnote)
          .foregroundStyle(ThemingAssets.Brand.Core.swissRed.swiftUIColor)
          .multilineTextAlignment(.leading)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding([.horizontal, .bottom], .x3)
      }

      if showsStrengthMeter {
        Divider()

        PasswordMeter(password: pinCode)
      }
    }
    .background(ThemingAssets.Background.groupedRow.swiftUIColor)
    .clipShape(.rect(cornerRadius: 20))
    .modifier(ShakeEffect(animatableData: CGFloat(attempts)))
  }

  // MARK: Private

  @Binding private var pinCode: String
  @FocusState private var isFocused: Bool

  private let placeholder: String
  private let accessibilityLabel: String
  private let errorMessage: String?
  private let attempts: Int
  private let showsStrengthMeter: Bool
  private let onSubmit: () -> Void
}
