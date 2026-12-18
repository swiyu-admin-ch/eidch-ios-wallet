import SwiftUI

// MARK: - InformationBody

public struct InformationBody: View {

  // MARK: Lifecycle

  public init(_ label: String, alt: String? = nil, identifier: String = InformationBody.defaultIdentifier) {
    text = Text(label)
    accessibilityText = alt ?? label
    self.identifier = identifier
  }

  /// For rich text (e.g. an inline bold run). VoiceOver reads the `Text` as is.
  public init(_ text: Text, identifier: String = InformationBody.defaultIdentifier) {
    self.text = text
    accessibilityText = nil
    self.identifier = identifier
  }

  // MARK: Public

  public static let defaultIdentifier = "secondaryText"

  public var body: some View {
    text
      .font(isEmphasized ? .custom.bodyBold : .custom.body)
      .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
      .multilineTextAlignment(.leading)
      .frame(maxWidth: .infinity, alignment: .leading)
      .if(let: accessibilityText) { value, view in
        view.accessibilityLabel(value)
      }
      .accessibilityIdentifier(identifier)
  }

  public func emphasized() -> InformationBody {
    var copy = self
    copy.isEmphasized = true
    return copy
  }

  // MARK: Private

  private let text: Text
  private let accessibilityText: String?
  private let identifier: String
  private var isEmphasized = false
}
