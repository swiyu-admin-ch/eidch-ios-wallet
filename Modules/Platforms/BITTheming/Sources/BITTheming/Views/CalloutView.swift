import SwiftUI

// MARK: - CalloutView

/// Warns about a consequence of continuing, such as sensitive data a report will include.
public struct CalloutView: View {

  // MARK: Lifecycle

  public init(text: String) {
    self.text = text
  }

  // MARK: Public

  public var body: some View {
    HStack(alignment: .top, spacing: .x2) {
      Image(systemName: "info.circle")
        .accessibilityHidden(true)
      Text(text)
        .font(.custom.footnote)
        .multilineTextAlignment(.leading)
    }
    .foregroundStyle(ThemingAssets.Component.Callout.Alert.symbol.swiftUIColor)
    .padding(.x4)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(ThemingAssets.Component.Callout.Alert.background.swiftUIColor)
    .clipShape(shape)
    .contentShape(.accessibility, shape)
    .overlay {
      shape.stroke(ThemingAssets.Component.Callout.Alert.border.swiftUIColor, lineWidth: 1)
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(text)
  }

  // MARK: Private

  private let text: String

  private var shape: AnyShape {
    if #available(iOS 26, *) {
      AnyShape(ConcentricRectangle(corners: .concentric(minimum: .fixed(.x3))))
    } else {
      AnyShape(RoundedRectangle(cornerRadius: .x3))
    }
  }
}
