import BITL10n
import BITTheming
import SwiftUI

// MARK: - PinCodeForm

public struct PinCodeForm: View {

  // MARK: Lifecycle

  public init(
    pinCode: Binding<String>,
    placeholder: String,
    accessibilityLabel: String? = nil,
    message: String?,
    errorMessage: String? = nil,
    attempts: Int = 0,
    textContentType: UITextContentType = .password,
    isSubmitEnabled: Bool,
    onSubmit: @escaping () -> Void)
  {
    _pinCode = pinCode
    self.placeholder = placeholder
    self.accessibilityLabel = accessibilityLabel
    self.message = message
    self.errorMessage = errorMessage
    self.attempts = attempts
    self.textContentType = textContentType
    self.isSubmitEnabled = isSubmitEnabled
    self.onSubmit = onSubmit
  }

  // MARK: Public

  public var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: .x2) {
        PinCodeTextField(
          pinCode: $pinCode,
          placeholder: placeholder,
          accessibilityLabel: accessibilityLabel ?? placeholder,
          errorMessage: errorMessage,
          attempts: attempts,
          onSubmit: onSubmit)
          .secureTextFieldAccessibilityIdentifier(AccessibilityIdentifier.pinField.rawValue)
          .secureTextFieldContentType(textContentType)

        if let message {
          Text(message)
            .font(.custom.footnote)
            .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
            .multilineTextAlignment(.leading)
            .padding(.leading, .x3)
            .accessibilityIdentifier(AccessibilityIdentifier.errorMessage.rawValue)
        }
      }
      .padding([.horizontal, .top], .x4)
    }
    .pinCodeSubmitButton(
      isEnabled: isSubmitEnabled,
      accessibilityIdentifier: AccessibilityIdentifier.continueButton.rawValue,
      action: onSubmit)
    .background(ThemingAssets.Background.system.swiftUIColor.ignoresSafeArea())
  }

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case pinField
    case continueButton
    case errorMessage = "wrongPinError"
  }

  // MARK: Private

  @Binding private var pinCode: String

  private let placeholder: String
  private let accessibilityLabel: String?
  private let message: String?
  private let errorMessage: String?
  private let attempts: Int
  private let textContentType: UITextContentType
  private let isSubmitEnabled: Bool
  private let onSubmit: () -> Void
}
