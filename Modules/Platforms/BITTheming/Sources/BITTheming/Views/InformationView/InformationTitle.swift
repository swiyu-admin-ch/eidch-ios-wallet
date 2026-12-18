import SwiftUI

// MARK: - InformationTitle

public struct InformationTitle: View {

  // MARK: Lifecycle

  public init(_ label: String, alt: String? = nil, identifier: String = InformationTitle.defaultIdentifier) {
    self.label = label
    self.alt = alt
    self.identifier = identifier
  }

  // MARK: Public

  public static let defaultIdentifier = "primaryText"

  public var body: some View {
    Text(label)
      .font(.custom.title)
      .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
      .multilineTextAlignment(.leading)
      .minimumScaleFactor(0.5)
      .frame(maxWidth: .infinity, alignment: .leading)
      .accessibilityLabel(alt ?? label)
      .accessibilityAddTraits(.isHeader)
      .accessibilityIdentifier(identifier)
      .accessibilityPriorityFocus()
  }

  // MARK: Private

  private let label: String
  private let alt: String?
  private let identifier: String
}
