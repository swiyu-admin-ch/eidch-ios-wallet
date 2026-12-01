import BITL10n
import BITTheming
import SwiftUI

// MARK: - NewPinCodeForm

public struct NewPinCodeForm: View {

  // MARK: Lifecycle

  public init(
    pinCode: Binding<String>,
    placeholder: String,
    accessibilityLabel: String? = nil,
    message: String,
    errorMessage: String? = nil,
    attempts: Int = 0,
    isSubmitEnabled: Bool,
    onSubmit: @escaping () -> Void)
  {
    _pinCode = pinCode
    self.placeholder = placeholder
    self.accessibilityLabel = accessibilityLabel
    self.message = message
    self.errorMessage = errorMessage
    self.attempts = attempts
    self.isSubmitEnabled = isSubmitEnabled
    self.onSubmit = onSubmit
  }

  // MARK: Public

  public var body: some View {
    ScrollView {
      VStack(spacing: .x4) {
        CalloutView(text: L10n.passwordWarningBody)

        VStack(alignment: .leading, spacing: .x2) {
          PinCodeTextField(
            pinCode: $pinCode,
            placeholder: placeholder,
            accessibilityLabel: accessibilityLabel ?? placeholder,
            errorMessage: errorMessage,
            attempts: attempts,
            showsStrengthMeter: true,
            onSubmit: onSubmit)
            .secureTextFieldAccessibilityIdentifier(AccessibilityIdentifier.pinField.rawValue)
            .secureTextFieldContentType(.newPassword)

          VStack(alignment: .leading, spacing: .x6) {
            Text(message)
              .font(.custom.footnote)
              .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
              .multilineTextAlignment(.leading)
              .accessibilityIdentifier(AccessibilityIdentifier.errorMessage.rawValue)

            VStack(alignment: .leading, spacing: 0) {
              Text(L10n.passwordRecommendationsTitle)
                .fontWeight(.semibold)

              ForEach(recommendations, id: \.self) { item in
                Text(item)
                  .multilineTextAlignment(.leading)
                  .padding(.leading, .x2)
              }
            }
            .font(.custom.footnote)
            .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
          }
          .padding(.leading, .x3)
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
    case errorMessage
  }

  // MARK: Private

  @Binding private var pinCode: String

  private let placeholder: String
  private let accessibilityLabel: String?
  private let message: String
  private let errorMessage: String?
  private let attempts: Int
  private let isSubmitEnabled: Bool
  private let onSubmit: () -> Void

  private let recommendations = [
    L10n.passwordRecommendationsPasswordManagerBody,
    L10n.passwordRecommendationsLengthBody,
    L10n.passwordRecommendationsCharactersBody,
  ]
}
