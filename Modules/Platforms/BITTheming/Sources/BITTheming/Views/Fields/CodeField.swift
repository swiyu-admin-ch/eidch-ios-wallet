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
    maxLength: Int? = nil,
    isFocused: FocusState<Bool>.Binding)
  {
    self.placeholder = placeholder
    _text = text
    self.errorMessage = errorMessage
    self.accessibilityLabel = accessibilityLabel
    self.keyboardType = keyboardType
    self.maxLength = maxLength.flatMap { $0 > 0 ? $0 : nil }
    self.isFocused = isFocused
    _fieldText = State(initialValue: text.wrappedValue)
  }

  // MARK: Public

  public var body: some View {
    VStack(alignment: .leading, spacing: .x2) {
      TextField(placeholder, text: $fieldText)
        .font(.custom.body)
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
        .keyboardType(keyboardType)
        .textContentType(.oneTimeCode)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .focused(isFocused)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityIdentifier(AccessibilityIdentifier.codeField.rawValue)
        .onChange(of: fieldText) { _, newValue in
          handleFieldTextChange(newValue)
        }
        .onChange(of: text) { _, newValue in
          if fieldText != newValue {
            fieldText = newValue
          }
        }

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

  @State private var fieldText: String

  private let placeholder: String
  private let errorMessage: String?
  private let accessibilityLabel: String
  private let keyboardType: UIKeyboardType
  private let maxLength: Int?
  private let isFocused: FocusState<Bool>.Binding

  private func handleFieldTextChange(_ newValue: String) {
    // The binding can reject an edit without changing `text`. Clamp the local
    // value too so the limit is still reflected in the field.
    let limitedValue = maxLength.map { String(newValue.prefix($0)) } ?? newValue
    if fieldText != limitedValue {
      fieldText = limitedValue
    }
    if text != limitedValue {
      text = limitedValue
    }
  }
}
