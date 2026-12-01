import SwiftUI
import UIKit

// MARK: - CodeField

public struct CodeField: View {

  // MARK: Lifecycle

  public init(
    _ placeholder: String,
    text: Binding<String>,
    errorMessage: String?,
    accessibilityLabel: String,
    keyboardType: UIKeyboardType = .numberPad,
    isFocused: FocusState<Bool>.Binding)
  {
    self.placeholder = placeholder
    _text = text
    self.errorMessage = errorMessage
    self.accessibilityLabel = accessibilityLabel
    self.keyboardType = keyboardType
    self.isFocused = isFocused
  }

  // MARK: Public

  public var body: some View {
    VStack(alignment: .leading, spacing: .x2) {
      TextField(placeholder, text: $text)
        .font(.custom.body)
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
        .keyboardType(keyboardType)
        .textContentType(.oneTimeCode)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .focused(isFocused)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityIdentifier(AccessibilityIdentifier.codeField.rawValue)

      if let errorMessage {
        Text(errorMessage)
          .font(.custom.caption1)
          .foregroundStyle(ThemingAssets.Brand.Bright.swissRedLabel.swiftUIColor)
          .accessibilityIdentifier(AccessibilityIdentifier.codeFieldError.rawValue)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case codeField
    case codeFieldError
  }

  @Binding private var text: String

  private let placeholder: String
  private let errorMessage: String?
  private let accessibilityLabel: String
  private let keyboardType: UIKeyboardType
  private let isFocused: FocusState<Bool>.Binding
}
