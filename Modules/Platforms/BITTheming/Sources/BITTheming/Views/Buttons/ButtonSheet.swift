import SwiftUI

// MARK: - ButtonSheet

public struct ButtonSheet<Content: View>: View {

  // MARK: Lifecycle

  public init(colorConfig: ColorConfig = .primary, @ViewBuilder _ content: @escaping () -> Content) {
    self.colorConfig = colorConfig
    self.content = content
  }

  // MARK: Public

  public enum ColorConfig {
    case primary
    case secondary
  }

  public var body: some View {
    content()
      .frame(maxWidth: .infinity, alignment: .center)
      .padding(.x4)
      .background { sheetBackground }
      .padding(.horizontal, .x4)
  }

  // MARK: Private

  private let content: () -> Content
  private let colorConfig: ColorConfig
  private let cornerRadius = CGFloat.x10

  private var shape: RoundedCorner {
    RoundedCorner(radius: cornerRadius, corners: [.allCorners])
  }

  private var backgroundColor: Color {
    switch colorConfig {
    case .primary: ThemingAssets.Background.ButtonSheet.primary.swiftUIColor
    case .secondary: ThemingAssets.Background.ButtonSheet.secondary.swiftUIColor
    }
  }

  @ViewBuilder
  private var sheetBackground: some View {
    if #available(iOS 26, *) {
      Color.clear
        .glassEffect(.regular, in: .rect(cornerRadius: cornerRadius, style: .continuous))
    } else {
      backgroundColor
        .clipShape(shape)
    }
  }

}
