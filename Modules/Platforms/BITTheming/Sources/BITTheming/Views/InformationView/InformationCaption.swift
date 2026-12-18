import SwiftUI

// MARK: - InformationCaption

public struct InformationCaption: View {

  // MARK: Lifecycle

  public init(_ label: String, alt: String? = nil, identifier: String = InformationCaption.defaultIdentifier) {
    self.label = label
    self.alt = alt
    self.identifier = identifier
  }

  // MARK: Public

  public static let defaultIdentifier = "tertiaryText"

  public var body: some View {
    Text(label)
      .font(.custom.footnote)
      .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
      .multilineTextAlignment(.leading)
      .frame(maxWidth: .infinity, alignment: .leading)
      .accessibilityLabel(alt ?? label)
      .accessibilityIdentifier(identifier)
  }

  // MARK: Private

  private let label: String
  private let alt: String?
  private let identifier: String
}
