import SwiftUI

public struct SectionFooter: View {

  public init(_ footer: String) {
    self.footer = footer
  }

  public var body: some View {
    Text(footer)
      .font(.custom.footnote)
      .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
  }

  private let footer: String
}
