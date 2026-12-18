import BITL10n
import SwiftUI

// MARK: - InformationLink

public struct InformationLink: View {

  // MARK: Lifecycle

  public init(
    _ label: String,
    alt: String? = nil,
    hint: String? = L10n.tkGlobalExternalLinkHint,
    identifier: String? = nil,
    action: @escaping () -> Void)
  {
    self.label = label
    self.alt = alt
    self.hint = hint
    self.identifier = identifier
    self.action = action
  }

  // MARK: Public

  public var body: some View {
    ButtonLinkText(label, action)
      .font(.custom.footnote)
      .foregroundStyle(ThemingAssets.Component.Link.label.swiftUIColor)
      .multilineTextAlignment(.leading)
      .accessibilityLabel(alt ?? label)
      .accessibilityAddTraits(.isLink)
      .if(let: hint) { value, view in
        view.accessibilityHint(value)
      }
      .if(let: identifier) { value, view in
        view.accessibilityIdentifier(value)
      }
  }

  // MARK: Private

  private let label: String
  private let alt: String?
  private let hint: String?
  private let identifier: String?
  private let action: () -> Void
}
