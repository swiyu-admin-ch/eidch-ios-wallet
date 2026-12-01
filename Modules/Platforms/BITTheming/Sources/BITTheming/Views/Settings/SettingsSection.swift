import SwiftUI

public struct SettingsSection<Content: View, Footer: View>: View {

  // MARK: Lifecycle

  public init(title: String = "", @ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer = { EmptyView() }) {
    self.title = title
    self.content = content()
    self.footer = footer()
  }

  // MARK: Public

  public var body: some View {
    Section {
      content
    } header: {
      sectionHeader(title)
    } footer: {
      footer
    }
    .listRowInsets(EdgeInsets())
    .textCase(nil)
  }

  // MARK: Private

  private let title: String
  private let content: Content
  private let footer: Footer

  @ViewBuilder
  private func sectionHeader(_ title: String) -> some View {
    if !title.isEmpty {
      Text(title)
        .foregroundStyle(ThemingAssets.Label.sectionHeader.swiftUIColor)
        .font(.custom.body)
        .fontWeight(.medium)
        .padding(.top, .x4)
        .padding(.leading, .x3)
        .padding(.bottom, .x2)
        .accessibilityAddTraits(.isHeader)
    }
  }
}
